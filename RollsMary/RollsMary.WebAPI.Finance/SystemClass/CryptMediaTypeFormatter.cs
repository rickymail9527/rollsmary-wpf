using System;
using System.IO;
using System.Net.Http.Formatting;
using System.Net.Http.Headers;
using System.Text;
using CryptLib;

namespace RollsMary.WebAPI.Finance {
    public sealed class CryptMediaTypeFormatter : JsonMediaTypeFormatter {
        public const string MediaType = "application/rollsmary-zip";

        // ***************************************************************************** //

        public CryptMediaTypeFormatter() {
            SupportedMediaTypes.Clear();
            SupportedMediaTypes.Add(new MediaTypeHeaderValue(MediaType));
        }

        public override object ReadFromStream(Type type, Stream readStream, Encoding effectiveEncoding, IFormatterLogger formatterLogger) {
            using (var inMemoryStream = new MemoryStream()) {
                // Read to memory stream.
                readStream.CopyTo(inMemoryStream);

                using (var crypt = new Crypt()) {
                    // Decrypt encrypted data from memory stream.
                    var plainTextBytes = crypt.DecryptAsBytes(inMemoryStream.GetBuffer(), 0, (int) inMemoryStream.Length);

                    // Continue as usual with plain text.
                    using (var outMemoryStream = new MemoryStream(plainTextBytes)) {
                        return base.ReadFromStream(type, outMemoryStream, effectiveEncoding, formatterLogger);
                    }
                }
            }
        }

        public override void WriteToStream(Type type, object value, Stream writeStream, Encoding effectiveEncoding) {
            using (var memoryStream = new MemoryStream()) {
                // Write to memory stream.
                base.WriteToStream(type, value, memoryStream, effectiveEncoding);
                if (memoryStream.Length <= 0) {
                    return;
                }

                using (var crypt = new Crypt()) {
                    // Encrypt plain text from memory stream.
                    var encryptedBytes = crypt.EncryptAsBytes(memoryStream.GetBuffer(), 0, (int) memoryStream.Length);

                    // Write encrypted data to original stream.
                    writeStream.Write(encryptedBytes, 0, encryptedBytes.Length);
                }
            }
        }
    }
}
