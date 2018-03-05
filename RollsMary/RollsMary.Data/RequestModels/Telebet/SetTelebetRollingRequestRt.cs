using RollsMary.Data.DataContext.TelebetContext;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class SetTelebetRollingRequestRt : BaseListRt {
        [DataMember]
        public GetTelebetRollingRequestResult pData { get; set; }

        [DataMember]
        public long pUpdateBy { get; set; }

        [DataMember]
        public long pRequestUpdBy { get; set; }

    }
}
