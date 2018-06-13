using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {

    [DataContract]
    public class GetCapitalTranWithSameRefNoRt : BaseListRt {

        [DataMember]
        public long pRowId { get; set; }

        [DataMember]
        public string pRefNo { get; set; }
    }
}