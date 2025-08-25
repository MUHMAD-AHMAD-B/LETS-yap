import 'dart:developer';

import 'package:googleapis_auth/auth_io.dart';

class NotificationAccessToken {
  static String? _token;

  //to generate token only once for an app run
  static Future<String?> get getToken async => _token ?? await _getAccessToken();

  // to get admin bearer token
  static Future<String?> _getAccessToken() async {
    try {
      const fMessagingScope =
          'https://www.googleapis.com/auth/firebase.messaging';

      final client = await clientViaServiceAccount(


        ServiceAccountCredentials.fromJson({
          "type": "service_account",
          "project_id": "lets-yapp-5d062",
          "private_key_id": "8c6d22cbc643b42e460fd3df1e35343a0d72ed4e",
          "private_key": "-----BEGIN PRIVATE KEY-----\nMIIEvQIBADANBgkqhkiG9w0BAQEFAASCBKcwggSjAgEAAoIBAQCcIvlU724q5mCa\ncpVAgPJaaCHRqcA0VHG9auHYaGDh5LPce9NXHyejeSsAf1U2jdn2FvxNxutXamBB\n3pZPAT+x6Hd6oc9YiEPhmcvmX9hrF/O3fqi8ILbo+Zbh5F3l9tcTVkK2y5i4uOlE\ngQBL5a8ZM0B852Ob+I9ePrZ/5GMIjNuR/BmhjolJipC2hTlSeq2Zsskt03sHhrMZ\nbgzOCAVFR3e3dZqhw6QxhlcKtuCuy/rGMyH5+6KIulxjVpHs/L5gQvPpAU/BX7+6\njhB7rTkXjRqqrXseakhOBx+XxyNv6k97HPxYazVaA/LW8MoXw7sDTMPRvf53Uun8\nu3Sj4F/PAgMBAAECggEAGQPxdo411GG8sIITL5Z5PcrZQEI2LSwqXPK25Hk0rHx7\n5KNiJN809pf/L8E24dqwRSFBoyRvqD2+1k7XPikxD0vzeI5cLg8G8So25N4OSno3\n7fo5BosnQwRaDC8ObD20D8EOR0MvYMkfdn5EkeRmvV7cwiZAa0jTj4H0s2DgDQpj\n8xQUezK1nZR40rU6HsGZK2C0hxUBdgGSSIDU00k7OKcGIaRe2cz4IhCF3haVt3lC\nL7CVyjNo9uw1PLIMabliDLC0FFymWsQbe8rvD8vEGLdpHCrbf5nLs0fFxjB8o6pO\n5V1ookdKni1yYlksW+aTz3jvAFf2TW7of+jJYmN1QQKBgQDcriNYX6vD5/QOngSP\n2gz0K3DV7HFcXRPS5Z1F3YSv94kXJ7OZfabCOQObjCwErIsEhR4HfZGWPMqKWcTL\nznSLYtzGdxbcKMYLVaxOrBSQ7LFrkSyq4KYbdkBrvuqAvSN6j/17K8G6LIes1V/u\nt6kWUNf+779igVQk5dgwq32DRwKBgQC1IE+MtaqT1QFV7/rvyRZxPUFFFUPfyXwi\nLOm19638zbzYsdSFn3wdxsHt8q6nyItt/YdEjGD/qMA5lexxq1AH7mkultwMoAy6\nWG/5hyoqQJ4zD0OTnnp21lOAToSZn/rxyyC5Qh585bTS1eLO9rTu3NxgZvHd2l3O\n99gEy4EzOQKBgGdZFix5AZQJuP5vemt0DsT64ykMRjqfTH1kEzd4+n7+SjGR4kZr\n1gD3en0KNEMsGx7OyLVxVREq/x+z0rovwdzVO9emRgps/fKo+L0PUcJdVumtX2HX\nO3N4+cp76o7IBSmM7YUVhPCPkiqa8wZ09LcCvWUjGlojfyiYi5qfdXRZAoGALoym\nRShvNV0Z4ccyO6v3e5TdkG6dqgbzQyk9y0ljSsRpU1uoncrWMCTjtE6Zen987gCp\nYgGd8DajaGlSggggIlmwaIvW89uySbXu2TdWq9M9lSvIF0k0ehQtE52aUI0gBkJJ\nH7OReFHkvgbAKqaW64iRjqkGYhj74PQrbVgL1WkCgYEAvAWxzI0JRpbAch6VGk+o\nRg4HfRn/WQCsXkvb/2qq6VuyfgY5Pv+UfqIf/IPusJgA8gGfoRtScvMAehcJ0hwi\ndRrLkKCCZ9OsI/9322goOdq9DjhQTVGLk1wQ70viOXwdLzt32/DWw4QKNTed2pA+\nk6s2fBewh3s7ikiLRn40OJw=\n-----END PRIVATE KEY-----\n",
          "client_email": "firebase-adminsdk-hz1nl@lets-yapp-5d062.iam.gserviceaccount.com",
          "client_id": "102326985750379287453",
          "auth_uri": "https://accounts.google.com/o/oauth2/auth",
          "token_uri": "https://oauth2.googleapis.com/token",
          "auth_provider_x509_cert_url": "https://www.googleapis.com/oauth2/v1/certs",
          "client_x509_cert_url": "https://www.googleapis.com/robot/v1/metadata/x509/firebase-adminsdk-hz1nl%40lets-yapp-5d062.iam.gserviceaccount.com",
          "universe_domain": "googleapis.com"
        }
        ),
        [fMessagingScope],
      );

      _token = client.credentials.accessToken.data;

      return _token;
    } catch (e) {
      log('$e');
      return null;
    }
  }
}