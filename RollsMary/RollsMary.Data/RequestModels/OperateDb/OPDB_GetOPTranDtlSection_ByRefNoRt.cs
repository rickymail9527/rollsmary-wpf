using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {

    [DataContract]
    public class OPDB_GetOPTranDtlSection_ByRefNoRt : BaseListRt {
        [DataMember]
        public string pRefNo { get; set; }
    }
}
