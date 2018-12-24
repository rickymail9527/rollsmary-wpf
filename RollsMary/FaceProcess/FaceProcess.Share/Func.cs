using System;
using System.IO;
using System.Net;
using System.Security.Cryptography;
using System.Text;

namespace FaceProcess.Share {

    public static class Func {

        public static string PostRequest(string pEndPoint, string pContent) {
            string _RSAPublicKey = "<RSAKeyValue><Modulus>pw7Eh5TTVwbmc900EmpPyIZicRjGkYKFo+qMn/eRXs0SM6MWYzocytFEcIbl6Sb+rbNOEQUWRqF9XIX54mzdx1j/bd5thCmn8yjEbSMwEdHQxyjZT8s1RIZ4NYvvYwI9MAVJwu0awdSp4g7o5tL2snmGhJWXANXE6snN+UygZJc=</Modulus><Exponent>AQAB</Exponent></RSAKeyValue>";

            HttpWebResponse _response = null;
            string _responseFromServer = string.Empty;

            HttpWebRequest _http = WebRequest.CreateHttp(pEndPoint);
            if (pEndPoint.ToUpper().StartsWith("HTTPS")) {
            }

            _http.Accept = "application/json";
            _http.ContentType = "application/json";
            _http.Method = "POST";
            _http.Headers.Add("Cache-Control", "no-cache");

            using (RSACryptoServiceProvider _rsa = new RSACryptoServiceProvider()) {
                _rsa.FromXmlString(_RSAPublicKey);
                _http.Headers.Add("Identity", Convert.ToBase64String(_rsa.Encrypt(Encoding.Unicode.GetBytes(DateTime.UtcNow.ToString("yyyy-MM-dd HH:mm")), false)));
            }

            byte[] _bytes = Encoding.UTF8.GetBytes(pContent);
            Stream _requestStream = _http.GetRequestStream();
            _requestStream.Write(_bytes, 0, _bytes.Length);
            _requestStream.Close();

            try {
                _response = (HttpWebResponse)_http.GetResponse();
            } catch (Exception ex) {
                throw ex;
            }
            if (_response != null) {
                Stream _responseStream = _response.GetResponseStream();
                StreamReader sr = new StreamReader(_responseStream);
                _responseFromServer = sr.ReadToEnd();
                _responseStream.Close();
                sr.Close();
            }
            return _responseFromServer;
        }
    }
}