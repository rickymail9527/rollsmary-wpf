using System.Collections.Generic;

namespace FaceProcess.Utils.Models {

    public class CreatePersonResultModel : FaceBaseResultModel {
        public string group_guid { get; set; }

        public List<string> photo_guid_list { get; set; }
    }
}