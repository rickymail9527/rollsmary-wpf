using FaceProcess.Share.Models;
using System.Collections.Generic;

namespace FaceProcess.Utils.Models {

    public class DetectFacesFromImageResultModel : FaceBaseResultModel {
        public List<FaceModel> FaceList { get; set; }
    }
}