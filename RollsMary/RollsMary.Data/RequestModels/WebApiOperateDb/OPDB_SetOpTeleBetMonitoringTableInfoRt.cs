using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {
    [DataContract]
    public class OPDB_SetOpTeleBetMonitoringTableInfoRt : BaseRt {
        [DataMember]
        public string pOpRefNo { get; set; }
        [DataMember]
        public string pTableName { get; set; }
        [DataMember]
        public int pSeatID { get; set; }
    }
}
