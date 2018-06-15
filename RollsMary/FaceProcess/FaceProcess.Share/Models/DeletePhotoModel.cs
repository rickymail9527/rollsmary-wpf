using Newtonsoft.Json;
using System.Drawing;
using System.IO;

namespace FaceProcess.Share.Models {

    public class DeletePhotoModel {
        public string group_guid { get; set; }        
        public string photo_guid { get; set; }
    }
}