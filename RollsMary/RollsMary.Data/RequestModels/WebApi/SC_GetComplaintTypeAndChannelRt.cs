using System.Runtime.Serialization;
// 2.3 Get RollsMary User List
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SC_GetComplaintTypeAndChannelRt {
        [DataMember]
        public string wLangCd { get; set; }
    }

}
