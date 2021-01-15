using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SC.Models.RequestModel {

    [DataContract]
    public class SC_GetDeviceListRt : BaseRt
    {
        
        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pUsageType { get; set; }

        [DataMember]
        public char pStatus { get; set; }

    }
}
