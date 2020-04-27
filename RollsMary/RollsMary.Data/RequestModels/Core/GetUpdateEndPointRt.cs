using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {

    [DataContract]
    public class GetUpdateEndPointRt : BaseListRt {

        [DataMember]
        public string pLocationGrp { get; set; }

    }
}