using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SC.Models.RequestModel {

    [DataContract]
    public class SC_PrintQRCode_PitRt : BaseRt
    {

        [DataMember]
        public string pLicense_Key { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pQRStr { get; set; }

    }
}
