using System.Runtime.Serialization;
// 2.1 Get Service Counter (CRM)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SC_GetServiceCounterRt {
        [DataMember]
        public string wName { get; set; }        
    }

}
