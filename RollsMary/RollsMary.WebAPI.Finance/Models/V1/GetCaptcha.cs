using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetCaptchaRt {

        [JsonProperty(PropertyName = "imageWidth")]
        public int pImageWidth { get; set; }

        [JsonProperty(PropertyName = "imageHeight")]
        public int pImageHeight { get; set; }


        [JsonProperty(PropertyName = "imageFrColor")]
        public string pImgForeColorCode { get; set; }

        [JsonProperty(PropertyName = "imageBkColor")]
        public string pImgBackColorCode { get; set; }




        [JsonProperty(PropertyName = "fontSize")]
        public int pFontSize { get; set; }

        [JsonProperty(PropertyName = "fontX")]
        public int pFontX { get; set; }

        [JsonProperty(PropertyName = "fontY")]
        public int pFontY { get; set; }


        //[JsonProperty(PropertyName = "fontColor")]
        //public string pFontColorCode { get; set; }
    }

    public class GetCaptchaRp {
        
        [JsonProperty(PropertyName = "captchaID")]
        public string CaptchaID { get; set; }

        [JsonProperty(PropertyName = "captchaImage")]
        public string CaptchaImage { get; set; }

    }
}