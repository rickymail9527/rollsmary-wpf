using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {
    [DataContract]
    public class GetSMSDisplayTypeListRt : BaseRt {
        [DataMember]
        public string[] pRecSourceList { get; set; }

        [DataMember]
        public string[] pCategoryList { get; set; }
    }
}
