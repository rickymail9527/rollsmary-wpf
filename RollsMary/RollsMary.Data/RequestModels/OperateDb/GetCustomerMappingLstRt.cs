using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetCustomerMappingLstRt : BaseListRt {

        [DataMember]
        public long? pCustRID { get; set; }

    }
}
