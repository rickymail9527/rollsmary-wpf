using CRM.Data.DataContext.ShareContext;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetTaskSheetRp : BaseRp {
        [DataMember]
        public GetTaskSheetResult wLst { get; set; }
    }
}