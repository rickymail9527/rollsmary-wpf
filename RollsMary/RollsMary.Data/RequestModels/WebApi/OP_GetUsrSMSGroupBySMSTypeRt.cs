using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class OP_GetUsrSMSGroupBySMSTypeRt : BaseListRt {

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pSMSType { get; set; }


    }
}