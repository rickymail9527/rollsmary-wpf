using System.Runtime.Serialization;
// 2.3 Get RollsMary User List
namespace RollsMary.WebAPI.SC.Models.RequestModel
{
    [DataContract]
    public class SC_GetUserListRt
    {
        [DataMember]
        public string wADAccount { get; set; }
        [DataMember]
        public string wLangCd { get; set; }
    }

}

