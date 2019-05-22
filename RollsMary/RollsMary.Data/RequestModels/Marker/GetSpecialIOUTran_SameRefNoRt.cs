using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetSpecialIOUTran_SameRefNoRt : BaseListRt {

        [DataMember]
        public long pRowId { get; set; }

        [DataMember]
        public string pRefNo { get; set; }
    }
}