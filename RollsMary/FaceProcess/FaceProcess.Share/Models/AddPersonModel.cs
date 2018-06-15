using Newtonsoft.Json;
using System.Drawing;
using System.IO;

namespace FaceProcess.Share.Models {

    public class AddPersonModel {
        public string group_name { get; set; }

        [JsonIgnore]
        public Image image {
            get {
                using (var _ms = new MemoryStream(image_byte_array)) {
                    return Image.FromStream(_ms);
                }
            }
        }

        public byte[] image_byte_array { get; set; }
    }
}