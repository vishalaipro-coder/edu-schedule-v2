const functions = require('firebase-functions');
const admin = require('firebase-admin');

// Initialize the Firebase Admin SDK
admin.initializeApp();

/**
 * Trigger: When a substitution is automatically (or manually) assigned.
 * We listen to the audit log for a clean decoupled approach.
 */
exports.notifyOnSubstitutionAssigned = functions.firestore
  .document('schools/{schoolId}/audit_log/{logId}')
  .onCreate(async (snap, context) => {
    const data = snap.data();

    // Only process 'substitution_auto_assigned' or 'substitution_assigned' actions
    if (!data.action || !data.action.includes('substitution_assigned')) {
      return null;
    }

    const details = data.details || {};
    const assignedTeacherId = details.assignedTeacherId;

    if (!assignedTeacherId) {
      console.log('No assignedTeacherId found in details', details);
      return null;
    }

    // 1. Get the assigned teacher's FCM token from the global 'users' collection
    let userDoc;
    try {
      userDoc = await admin.firestore().collection('users').doc(assignedTeacherId).get();
    } catch (e) {
      console.error('Error fetching user document:', e);
      return null;
    }

    if (!userDoc.exists) {
      console.log('User document does not exist for uid:', assignedTeacherId);
      return null;
    }

    const fcmToken = userDoc.data().fcmToken;
    if (!fcmToken) {
      console.log('User', assignedTeacherId, 'does not have an FCM token. Skipping notification.');
      return null;
    }

    // 2. Build the notification payload
    const subject = details.subject || 'a class';
    const period = details.period || 'a period';
    
    const message = {
      token: fcmToken,
      notification: {
        title: 'New Substitution Assigned',
        body: `You have been assigned to cover ${subject} during ${period}.`,
      },
      data: {
        type: 'substitution_assignment',
        slotId: details.slotId || '',
        schoolId: context.params.schoolId,
      },
      android: {
        priority: 'high',
        notification: {
          channelId: 'edu_schedule_channel_id',
        },
      },
    };

    // 3. Send the message via FCM
    try {
      const response = await admin.messaging().send(message);
      console.log('Successfully sent message:', response);
    } catch (error) {
      console.error('Error sending message:', error);
    }

    return null;
  });

/**
 * Trigger: When a leave request is updated (approved/rejected).
 */
exports.notifyOnLeaveStatusChange = functions.firestore
  .document('schools/{schoolId}/leaves/{leaveId}')
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();

    if (before.status === after.status) {
      return null;
    }

    if (after.status !== 'approved' && after.status !== 'rejected') {
      return null;
    }

    const teacherId = after.teacherId;
    if (!teacherId) return null;

    let userDoc;
    try {
      userDoc = await admin.firestore().collection('users').doc(teacherId).get();
    } catch (e) {
      console.error('Error fetching user:', e);
      return null;
    }

    if (!userDoc.exists || !userDoc.data().fcmToken) {
      console.log('No FCM token for teacher:', teacherId);
      return null;
    }

    const fcmToken = userDoc.data().fcmToken;
    const leaveDate = after.startDate || 'your requested date';
    const statusText = after.status.toUpperCase();
    
    const message = {
      token: fcmToken,
      notification: {
        title: `Leave ${statusText}`,
        body: `Your leave request for ${leaveDate} has been ${after.status}.`,
      },
      data: {
        type: 'leave_update',
        leaveId: context.params.leaveId,
        schoolId: context.params.schoolId,
      },
    };

    try {
      await admin.messaging().send(message);
      console.log('Successfully sent leave notification');
    } catch (error) {
      console.error('Error sending leave notification:', error);
    }

    return null;
  });
