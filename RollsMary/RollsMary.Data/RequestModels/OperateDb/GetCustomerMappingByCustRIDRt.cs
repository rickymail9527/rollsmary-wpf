using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetCustomerMappingByCustRIDRt : BaseListRt {

        [DataMember]
        public long? pCustRID { get; set; }

    }
}
