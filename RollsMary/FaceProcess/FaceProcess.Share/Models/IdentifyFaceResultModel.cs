using System.Collections.Generic;

namespace FaceProcess.Share.Models {

    public class IdentifyFaceResultModel : BaseResultModel {
        public List<PersonIdentity> person_list { get; set; }
    }

    public class PersonIdentity {
        public string person_guid { get; set; }
        public string name { get; set; }
        public int photo_cnt { get; set; }
    }
}