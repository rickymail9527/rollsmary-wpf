using System;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using Org.BouncyCastle.Crypto.Engines;
using Org.BouncyCastle.Crypto.Modes;
using Org.BouncyCastle.Crypto.Parameters;
using Org.BouncyCastle.Security;

namespace CryptLib {
    public sealed class Crypt : IDisposable {
        private const string CryptAlgorithm = "AES256";
        private const string CryptPassphrase = "\"use strict\";(function(e){";
        private const int CryptIvLen = 12;
        private const int CryptSaltLen = 128;
        private const int CryptKeyLen = 32; // Corresponds to AES-256.
        private const int CryptAuthTagLength = 16;
        private const int CryptPbkdf2IterationCount = 50;
        private const string CryptSeparator = "."; // Use dot character, which is not in base64.

        // ***************************************************************************** //

        private readonly RandomNumberGenerator _cryptoRandom = RandomNumberGenerator.Create();

        // ***************************************************************************** //

        public void Dispose() {
            _cryptoRandom.Dispose();
        }

        public byte[] EncryptAsBytes(string plainTextString) {
            if (plainTextString == null) throw new ArgumentNullException(nameof(plainTextString));

            return EncryptAsBytes(Encoding.UTF8.GetBytes(plainTextString));
        }

        public byte[] EncryptAsBytes(byte[] plainTextBytes) {
            if (plainTextBytes == null) throw new ArgumentNullException(nameof(plainTextBytes));

            return EncryptAsBytes(plainTextBytes, 0, plainTextBytes.Length);
        }

        public byte[] EncryptAsBytes(byte[] plainTextBytes, int plainTextOffset, int plainTextLength) {
            if (plainTextBytes == null) throw new ArgumentNullException(nameof(plainTextBytes));
            if (plainTextOffset < 0) throw new ArgumentOutOfRangeException(nameof(plainTextOffset), "Invalid negative offset.");
            if (plainTextLength < 0) throw new ArgumentOutOfRangeException(nameof(plainTextLength), "Invalid negative length.");
            if (plainTextOffset + plainTextLength > plainTextBytes.Length) throw new ArgumentException("Invalid offset or length.");

            return Encoding.UTF8.GetBytes(EncryptAsString(plainTextBytes, plainTextOffset, plainTextLength));
        }

        public string EncryptAsString(string plainTextString) {
            if (plainTextString == null) throw new ArgumentNullException(nameof(plainTextString));

            return EncryptAsString(Encoding.UTF8.GetBytes(plainTextString));
        }

        public string EncryptAsString(byte[] plainTextBytes) {
            if (plainTextBytes == null) throw new ArgumentNullException(nameof(plainTextBytes));

            return EncryptAsString(plainTextBytes, 0, plainTextBytes.Length);
        }

        public string EncryptAsString(byte[] plainTextBytes, int plainTextOffset, int plainTextLength) {
            if (plainTextBytes == null) throw new ArgumentNullException(nameof(plainTextBytes));
            if (plainTextOffset < 0) throw new ArgumentOutOfRangeException(nameof(plainTextOffset), "Invalid negative offset.");
            if (plainTextLength < 0) throw new ArgumentOutOfRangeException(nameof(plainTextLength), "Invalid negative length.");
            if (plainTextOffset + plainTextLength > plainTextBytes.Length) throw new ArgumentException("Invalid offset or length.");

            // ***************************************************************************** //
            // Generate IV and salt.
            // ***************************************************************************** //

            var iv = GenerateCryptographicallySecureRandomBytes(CryptIvLen);
            var salt = GenerateCryptographicallySecureRandomBytes(CryptSaltLen);

            // ***************************************************************************** //
            // Generate key.
            // ***************************************************************************** //

            var key = GenerateKey(salt);

            // ***************************************************************************** //
            // Encrypt.
            // ***************************************************************************** //

            var ciphertextAndAuthTag = DoEncryptOrDecrypt(true, key, iv, plainTextBytes, plainTextOffset, plainTextLength); // ciphertext and auth tag are concatenated in the Bouncy Castle library. https://github.com/bcgit/bc-csharp/blob/a0470b218dd2111881a2b07cfba8489e4c3d7229/crypto/src/crypto/modes/GCMBlockCipher.cs#L480
            if (ciphertextAndAuthTag.Length < CryptAuthTagLength) {
                throw new Exception($"Invalid result from {nameof(DoEncryptOrDecrypt)}.");
            }

            // ***************************************************************************** //
            // Join components together.
            // ***************************************************************************** //

            var componentArray = new[] {
                "0", // Version string, for compatibility.
                Convert.ToBase64String(iv),
                Convert.ToBase64String(salt),
                Convert.ToBase64String(ciphertextAndAuthTag, 0, ciphertextAndAuthTag.Length - CryptAuthTagLength),
                Convert.ToBase64String(ciphertextAndAuthTag, ciphertextAndAuthTag.Length - CryptAuthTagLength, CryptAuthTagLength),
            };
            return string.Join(CryptSeparator, componentArray);
        }

        public string DecryptAsString(byte[] encryptedBytes) {
            if (encryptedBytes == null) throw new ArgumentNullException(nameof(encryptedBytes));

            return DecryptAsString(encryptedBytes, 0, encryptedBytes.Length);
        }

        public string DecryptAsString(byte[] encryptedBytes, int encryptedOffset, int encryptedLength) {
            if (encryptedBytes == null) throw new ArgumentNullException(nameof(encryptedBytes));
            if (encryptedOffset < 0) throw new ArgumentOutOfRangeException(nameof(encryptedOffset), "Invalid negative offset.");
            if (encryptedLength < 0) throw new ArgumentOutOfRangeException(nameof(encryptedLength), "Invalid negative length.");
            if (encryptedOffset + encryptedLength > encryptedBytes.Length) throw new ArgumentException("Invalid offset or length.");

            return DecryptAsString(Encoding.UTF8.GetString(encryptedBytes, encryptedOffset, encryptedLength));
        }

        public string DecryptAsString(string encryptedString) {
            if (encryptedString == null) throw new ArgumentNullException(nameof(encryptedString));

            return Encoding.UTF8.GetString(DecryptAsBytes(encryptedString));
        }

        public byte[] DecryptAsBytes(byte[] encryptedBytes) {
            if (encryptedBytes == null) throw new ArgumentNullException(nameof(encryptedBytes));

            return DecryptAsBytes(encryptedBytes, 0, encryptedBytes.Length);
        }

        public byte[] DecryptAsBytes(byte[] encryptedBytes, int encryptedOffset, int encryptedLength) {
            if (encryptedBytes == null) throw new ArgumentNullException(nameof(encryptedBytes));
            if (encryptedOffset < 0) throw new ArgumentOutOfRangeException(nameof(encryptedOffset), "Invalid negative offset.");
            if (encryptedLength < 0) throw new ArgumentOutOfRangeException(nameof(encryptedLength), "Invalid negative length.");
            if (encryptedOffset + encryptedLength > encryptedBytes.Length) throw new ArgumentException("Invalid offset or length.");

            return DecryptAsBytes(Encoding.UTF8.GetString(encryptedBytes, encryptedOffset, encryptedLength));
        }

        public byte[] DecryptAsBytes(string encryptedString) {
            if (encryptedString == null) throw new ArgumentNullException(nameof(encryptedString));

            // ***************************************************************************** //
            // Get each component back.
            // ***************************************************************************** //

            var componentArray = encryptedString.Split(new[] {CryptSeparator}, StringSplitOptions.None);
            if (componentArray.Length != 5 || componentArray[0] != "0") {
                throw new Exception("Invalid encrypted string.");
            }

            var iv = Convert.FromBase64String(componentArray[1]);
            var salt = Convert.FromBase64String(componentArray[2]);
            var ciphertext = Convert.FromBase64String(componentArray[3]);
            var authTag = Convert.FromBase64String(componentArray[4]);

            // ***************************************************************************** //
            // Generate key.
            // ***************************************************************************** //

            var key = GenerateKey(salt);

            // ***************************************************************************** //
            // Decrypt.
            // ***************************************************************************** //

            var ciphertextAndAuthTag = ciphertext.Concat(authTag).ToArray(); // ciphertext and auth tag are concatenated in the Bouncy Castle library. https://github.com/bcgit/bc-csharp/blob/a0470b218dd2111881a2b07cfba8489e4c3d7229/crypto/src/crypto/modes/GCMBlockCipher.cs#L487
            var plainTextBytes = DoEncryptOrDecrypt(false, key, iv, ciphertextAndAuthTag, 0, ciphertextAndAuthTag.Length);
            return plainTextBytes;
        }

        private byte[] GenerateCryptographicallySecureRandomBytes(int byteCount) {
            var bytes = new byte[byteCount];
            _cryptoRandom.GetBytes(bytes);
            return bytes;
        }

        private static byte[] GenerateKey(byte[] salt) {
            if (salt == null) throw new ArgumentNullException(nameof(salt));

            return new Rfc2898DeriveBytes(CryptPassphrase, salt, CryptPbkdf2IterationCount, HashAlgorithmName.SHA1).GetBytes(CryptKeyLen);
        }

        private static byte[] DoEncryptOrDecrypt(bool isEncrypt, byte[] key, byte[] iv, byte[] inputBytes, int inputOffset, int inputLength) {
            if (key == null) throw new ArgumentNullException(nameof(key));
            if (iv == null) throw new ArgumentNullException(nameof(iv));
            if (inputBytes == null) throw new ArgumentNullException(nameof(inputBytes));
            if (inputOffset < 0) throw new ArgumentOutOfRangeException(nameof(inputOffset), "Invalid negative offset.");
            if (inputLength < 0) throw new ArgumentOutOfRangeException(nameof(inputLength), "Invalid negative length.");
            if (inputOffset + inputLength > inputBytes.Length) throw new ArgumentException("Invalid offset or length.");

            var keyParameter = ParameterUtilities.CreateKeyParameter(CryptAlgorithm, key);
            var cipherParameters = new AeadParameters(keyParameter, CryptAuthTagLength * 8, iv);

            var cipher = new GcmBlockCipher(new AesEngine());
            cipher.Init(isEncrypt, cipherParameters);

            var outputBytes = new byte[cipher.GetOutputSize(inputLength)];
            var processedByteCount = cipher.ProcessBytes(inputBytes, inputOffset, inputLength, outputBytes, 0);
            cipher.DoFinal(outputBytes, processedByteCount);

            return outputBytes;
        }
    }
}
