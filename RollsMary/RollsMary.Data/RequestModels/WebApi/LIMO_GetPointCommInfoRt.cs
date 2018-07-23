using System.Runtime.Serialization;
// LIMO Sync Expense 
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class LIMO_GetPointCommInfoRt {
        [DataMember]
        public string AgentCodeIn { get; set; }
    }

}
