using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class GetCustWinLossTranByCustomerRt : BaseListRt {

        [DataMember]
        public System.Nullable<long> pRowID { get; set; }

        [DataMember]
        public System.Nullable<long> pCustomerRid { get; set; }

        [DataMember]
        public string pRollTranNo { get; set; }
    }
}