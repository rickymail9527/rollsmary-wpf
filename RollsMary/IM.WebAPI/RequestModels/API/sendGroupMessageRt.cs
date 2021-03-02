using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace IM.WebAPI.RequestModels.API {
    public class sendGroupMessageRt {
        //_requestNo, _deptCd_CRM, _userId, _userCName, _message, imageData
        [JsonProperty("requestNo")]
        [DisplayName("requestNo")]
        [Required]
        public string pRequestNo { get; set; }

        [JsonProperty("deptCd_CRM")]
        [DisplayName("deptCd_CRM")]
        [Required]
        public string pDeptCd_CRM { get; set; }

        [JsonProperty("userId")]
        [DisplayName("userId")]
        [Required]
        public string pUserId { get; set; }

        [JsonProperty("userCName")]
        [DisplayName("userCName")]
        [Required]
        public string pUserName { get; set; }

        [JsonProperty("message")]
        [DisplayName("message")]
        [Required(AllowEmptyStrings = true)]
        public string pMessage { get; set; }

        [JsonProperty("imageData")]
        public string pImageData { get; set; }

        [JsonProperty("imageExt")]
        public string pImageExt { get; set; }

        [JsonProperty("imageName")]
        public string pImageName { get; set; }
    }
}