using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class GetSMSCustWinLossTripRt : BaseListRt {

        [DataMember]
        public long pTableRid { get; set; }

        [DataMember]
        public string pTableName { get; set; }

        [DataMember]
        public string pSMSType { get; set; }
    }
}
