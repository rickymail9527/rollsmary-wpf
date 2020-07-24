using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOperateTranTripLstRt : BaseListRt {

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pOperateRefNo { get; set; }

        [DataMember]
        public long? pCustomerRID { get; set; }


        [DataMember]
        public string pCustCurrCode { get; set; }
    }
}
