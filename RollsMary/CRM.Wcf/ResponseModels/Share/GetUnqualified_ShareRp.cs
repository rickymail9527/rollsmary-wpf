using CRM.Data.DataContext.ShareContext;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetUnqualified_ShareRp : BaseRp {
        [DataMember]
        public GetUnqualified_ShareResult result { get; set; }
    }
}