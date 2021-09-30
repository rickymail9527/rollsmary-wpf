using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class EMI_GetAvailableBalRt {
        [DataMember]
        public string pCardNo { get; set; }
    }
}
