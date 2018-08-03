using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetUsrSMSTel_BySMSGrpRt : BaseListRt {

        [DataMember]
        public string pSMSGrp { get; set; }

        [DataMember]
        public string pType { get; set; }
    }
}