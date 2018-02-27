using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Report {
    [DataContract]
    public class GetAccessTokenRt : BaseRt {

        [DataMember]
        public string pParam { get; set; }
    }
}
