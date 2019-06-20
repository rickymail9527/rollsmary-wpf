using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {

    [DataContract]
    public class GetManilaCompRollComboRt : BaseListRt {
        [DataMember]
        public int? pCompNo { get; set; }
    }
}