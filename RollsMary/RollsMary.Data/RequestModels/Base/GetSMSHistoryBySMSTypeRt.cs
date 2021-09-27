using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class GetSMSHistoryBySMSTypeRt : BaseListRt {
        [DataMember]
        public long? pReferRowID { get; set; }

        [DataMember]
        public string pSMSType { get; set; }

    }

}
