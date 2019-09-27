using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {

    [DataContract]
    public class GetChipTranWithSameRefNoRt : BaseListRt {

        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public string pRefNo { get; set; }
    }
}