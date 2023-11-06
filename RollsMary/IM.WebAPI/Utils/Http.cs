using System.IO;
using System.Net;
using System.Text;

namespace IM.WebAPI.Utils {
    public class Http {
        public static string Post(string url, string content) {
            var _http = WebRequest.CreateHttp(url);
            _http.Method = "POST";
            _http.Accept = "application/json";
            _http.ContentType = "application/json";
            _http.Headers.Add("Cache-Control", "no-cache");

            var _buffer = Encoding.UTF8.GetBytes(content);
            using (var _stream = _http.GetRequestStream()) {
                _stream.Write(_buffer, 0, _buffer.Length);
            }

            using (var _rp = (HttpWebResponse)_http.GetResponse()) {
                using (var _reader = new StreamReader(_rp.GetResponseStream())) {
                    return _reader.ReadToEnd();
                }
            }
        }
    }
}