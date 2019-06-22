using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {

    [DataContract]
    public class GetmLookUpListRt : BaseRt {

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pLang { get; set; }

        [DataMember]
        public string pUserLineGrp { get; set; }


    }
}