using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetGiftRt : BaseListRt {

        [DataMember]
        public string pGiftType { get; set; }

        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public string  pStatus { get; set; }


    }
}