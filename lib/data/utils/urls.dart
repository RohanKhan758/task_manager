class Urls {
  static const String _baseUrl = 'http://35.73.30.144:2005/api/v1';

  static const String registrationUrl = '$_baseUrl/Registration';
  static const String loginUrl = '$_baseUrl/Login';
  static const String profileUpdateUrl = '$_baseUrl/ProfileUpdate';
  static const String recoverVerifyEmailUrl = '$_baseUrl/RecoverVerifyEmail/softenghasan251@gmail.com';
  static const String recoverVerifyOtpUrl = '$_baseUrl/RecoverVerifyOtp/softenghasan25@gmail.com/159443';
  static const String recoverResetPasswordUrl = '$_baseUrl/RecoverResetPassword';

  /////user task

  static const String createTaskUrl = '$_baseUrl/createTask';
  static const String deleteTaskUrl = '$_baseUrl/deleteTask/65b4a19b279fb0f60f610bae';
  static const String updateTaskUrl = '$_baseUrl/updateTaskStatus/65b4a0bd51e55dd27a781a48/Completed';
  static const String listTaskUrl = '$_baseUrl/listTaskByStatus/New';
  static const String taskStatusUrl = '$_baseUrl/taskStatusCount';
}
