using System.Collections.Generic;

namespace FaceProcess.Share.Models {

    public class DetectFaceResultModel : BaseResultModel {
        public List<FaceModel> face_list { get; set; }
    }
}