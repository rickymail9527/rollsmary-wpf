using System.IO;
using System.Linq;
using System.Xml;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Helper {
    public static class Xml {
        private static string Serializer<T>(T value) {
            var _ms = new MemoryStream();
            var _xml = new XmlSerializer(typeof(T));
            var _setting = new XmlWriterSettings() { Indent = true, IndentChars = "    ", OmitXmlDeclaration = true };
            var _writer = XmlWriter.Create(_ms, _setting);
            //序列化对象  
            _xml.Serialize(_writer, value, new XmlSerializerNamespaces(new[] { new XmlQualifiedName(string.Empty, string.Empty) }));

            _ms.Position = 0;
            var _sr = new StreamReader(_ms);
            var _str = _sr.ReadToEnd();

            _writer.Dispose();
            _ms.Dispose();
            _sr.Dispose();

            return _str;
        }

        public static string Serializer<T>(params T[] list) {
            return string.Format("<DataSet>\r\n{0}\r\n</DataSet>", string.Join("\r\n", list.Where(item => item != null).Select(item => Serializer(item))));
        }
    }
}