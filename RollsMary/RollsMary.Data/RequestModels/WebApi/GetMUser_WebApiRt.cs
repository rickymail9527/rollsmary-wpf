using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetMUser_WebApiRt : BaseListRt {

        [DataMember]
        public string pRoleCd { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}