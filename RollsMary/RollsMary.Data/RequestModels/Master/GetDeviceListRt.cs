using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetDeviceListRt : BaseListRt {

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pUsageType { get; set; }

        [DataMember]
        public char? pStatus { get; set; }
    }
}