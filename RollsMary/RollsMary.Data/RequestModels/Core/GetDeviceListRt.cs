using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {
    [DataContract]
    public class GetDeviceListRt : BaseListRt {

        [DataMember]
        public string pCageCodeIn { get; set; }


    }
}
