using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetVwIOUTran_ByRowIDOutStandingRt : BaseListRt {

        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public string pRefNo { get; set; }
    }
}