using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOperateCustPhotoByDocumentRt : BaseListRt {
        [DataMember]
        public long pOpTranRID { get; set; }

        [DataMember]
        public long? pCustomerRID { get; set; }

    }
}
