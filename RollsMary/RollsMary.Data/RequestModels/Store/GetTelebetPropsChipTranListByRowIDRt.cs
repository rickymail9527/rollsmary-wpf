using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {
    [DataContract]
    public class GetTelebetPropsChipTranListByRowIDRt : BaseListRt {
        [DataMember]
        public long pRowID { get; set; }
    }
}
