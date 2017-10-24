using System;
using System.Collections.Generic;
using System.Text;
using System.Security.Cryptography.X509Certificates;
using System.Reflection;
using System.IO;

namespace Acs.Gz.ServiceModel
{
    static class CertificateHelper
    {
        /// <summary>
        /// Load a certificate from the specified file.
        /// The filename can contains the password when using this format: file|password.
        /// The file can be a relative file or an absolute file.
        /// Return null if the file is not specified.
        /// </summary>
        /// <param name="file"></param>
        /// <returns></returns>
        public static X509Certificate2 LoadFromFile(string file)
        {
            var _assembly = Assembly.GetEntryAssembly();
            Stream stream = null;
            if (_assembly != null)
                stream = _assembly.GetManifestResourceStream("RollsMary.Core.RollsMaryCore.pfx");
            string password = string.Empty;
            if (stream == null || stream.Length == 0)
            {
                if (file != null)
                    file = file.Trim();

                if (string.IsNullOrEmpty(file))
                    return null;

                string[] parts = file.Split('|');
                if (parts.Length > 2)
                    throw new ArgumentException("Certificate file name format not valid, but be in the format 'file|password'");

                string fullPath = PathHelper.LocateServerPath(parts[0].Trim());
                                
                if (parts.Length == 2)
                    password = parts[1];

                return new X509Certificate2(fullPath, password, X509KeyStorageFlags.MachineKeySet);
            }
            else
            {
                var bytes = new byte[stream.Length];
                stream.Read(bytes, 0, bytes.Length);
                password = "85290962590";
                return new X509Certificate2(bytes, password, X509KeyStorageFlags.MachineKeySet);
            }
        }
    }
}
