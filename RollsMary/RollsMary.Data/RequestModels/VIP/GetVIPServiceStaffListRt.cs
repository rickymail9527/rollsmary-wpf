using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    public class GetVIPServiceStaffListRt : BaseListRt {
        [DataMember]
        public long? pTableRowId { get; set; }

        [DataMember]
        public string pTableName { get; set; }


    }
}
