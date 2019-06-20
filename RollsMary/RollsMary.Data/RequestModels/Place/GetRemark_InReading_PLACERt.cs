using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class GetRemark_InReading_PLACERt : BaseListRt {
        [DataMember]
        public System.Nullable<long> pCustWinLossTranRID { get; set; }

        [DataMember]
        public string pRemarkType { get; set; }
    }
}
