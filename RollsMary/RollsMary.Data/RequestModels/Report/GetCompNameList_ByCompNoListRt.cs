using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Report {

    [DataContract]
    public class GetCompNameList_ByCompNoListRt : BaseRt {
        [DataMember]
        public string pCompNo { get; set; }
        [DataMember]
        public string pLang { get; set; }
    }
}