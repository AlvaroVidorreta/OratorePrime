# Android Keystore Configuration

## Generating Release Keystore

To generate a release keystore for signing the Android app, run:

```bash
keytool -genkey -v -keystore release.keystore -alias oratore-key -keyalg RSA -keysize 2048 -validity 10000
```

## Environment Variables

Set these environment variables for production builds:

```bash
export ANDROID_KEYSTORE_PATH=android/app/keystore/release.keystore
export ANDROID_KEYSTORE_PASSWORD=your_keystore_password
export ANDROID_KEY_ALIAS=oratore-key
export ANDROID_KEY_PASSWORD=your_key_password
```

## Gradle Properties (Alternative)

Add to `android/gradle.properties` (DO NOT commit to version control):

```properties
android.keystorePath=keystore/release.keystore
android.keystorePassword=your_keystore_password
android.keyAlias=oratore-key
android.keyPassword=your_key_password
```

## Security Notes

- Never commit keystore files or passwords to version control
- Store keystore files securely and create backups
- Use strong passwords for both keystore and key
- Consider using Android App Bundle (AAB) for Play Store distribution