using System.Runtime.Serialization;
using RollsMary.Share.Models;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class SetTelebetPropsChipTranRt : BaseRt {
        [DataMember]
        public TelebetPropsChipTran pData { get; set; }

        [DataMember]

        public long? pUpdateUserRid { get; set; }
    }


    public class TelebetPropsChipTran {
        public long RowID { get; set; }
        public long UpdBy { get; set; }
        public long ReservedBy { get; set; }
        public string RecordState { get; set; }


    }


}
