using CRM.Data.DataContext.ShareContext;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {

    [DataContract]
    public class GetComplaintForShareRp : BaseRp {

        [DataMember]
        public GetComplaintForShareResult[] wLst { get; set; }
    }
}