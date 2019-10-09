using RollsMary.Share.Models;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Report {

    [DataContract]
    public class GetCageNameList_ByCageNoListRt : BaseRt {
        [DataMember]
        public string pCageCodeIn { get; set; }
        [DataMember]
        public string pLang { get; set; }
    }
}
