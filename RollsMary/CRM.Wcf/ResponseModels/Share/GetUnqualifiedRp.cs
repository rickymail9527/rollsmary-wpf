using CRM.Data.DataContext.ShareContext;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetUnqualifiedRp : BaseRp {
        [DataMember]
        public GetUnqualifiedResult result { get; set; }
    }
}