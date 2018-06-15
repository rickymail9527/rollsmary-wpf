using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetSpecialSMSSetLstRt : BaseListRt {

        [DataMember]
        public string pSMSGrp { get; set; }

        [DataMember]
        public string pDesc { get; set; }

        [DataMember]
        public string pTel { get; set; }
    }
}