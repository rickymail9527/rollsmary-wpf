namespace FaceProcess.Share.Models {

    public class BaseResultModel {
        private string __code = "0";
        public string code { get { return __code; } set { __code = value; } }
        public string msg { get; set; }
    }
}