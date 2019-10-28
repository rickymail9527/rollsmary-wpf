using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetEditableLookUpItemRt : BaseRt {

        [DataMember]
        public string pRecTypes { get; set; }

        [DataMember]
        public string pRecCodeKeywords { get; set; }

        [DataMember]
        public string pTitleKeywords { get; set; }

        [DataMember]
        public char? pRecStatus { get; set; }
    }
}