using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class TG_GetRequestIDRemainTimeRt {
        [DataMember]
        public string RequestId { get; set; }        

    }
}
