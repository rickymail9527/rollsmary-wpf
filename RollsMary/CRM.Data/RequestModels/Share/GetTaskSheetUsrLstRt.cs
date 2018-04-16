using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    public class GetTaskSheetUsrLstRt : BaseListRt {
        [DataMember]
        public long pTaskSheetRid { get; set; }
        [DataMember]
        public string pCode { get; set; }
    }
}
