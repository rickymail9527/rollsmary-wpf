using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetAgentCategory_ByRowIDRt : BaseListRt {

        [DataMember]
        public long RowID { get; set; }
	}
}