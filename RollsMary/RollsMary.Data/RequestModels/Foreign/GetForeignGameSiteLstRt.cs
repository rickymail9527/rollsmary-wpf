using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Foreign {

    [DataContract]
    public class GetForeignGameSiteLstRt : BaseListRt {

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pGameSiteCode { get; set; }
    }
}