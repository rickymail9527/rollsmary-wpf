using System.Runtime.Serialization;
// 1.1   Get Credit Limit Info
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SC_GetCreditLimitRt {
        [DataMember]
        public string group_type { get; set; }        
    }

}
