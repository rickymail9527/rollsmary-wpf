using Newtonsoft.Json;
using System.Collections.Generic;
using System.Drawing;
using System.IO;

namespace FaceProcess.Share.Models {

    public class GetPersonPhotosResultModel : BaseResultModel {
        public List<string> photo_guid_list { get; set; }
    }

    //public class PhotoModel {
    //    public string guid { get; set; }

    //    [JsonIgnore]
    //    public Image image {
    //        get {
    //            using (var _ms = new MemoryStream(image_byte_array)) {
    //                return Image.FromStream(_ms);
    //            }
    //        }
    //    }

    //    public byte[] image_byte_array { get; set; }
    //}
}