using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {
    [DataContract]
    public class OPDB_GetValue_eRollTranRecordInsertXMLRt : BaseRt {
        [DataMember]
        public string pTranNo { get; set; }
        [DataMember]
        public string pRefNoOperate { get; set; }
    }
}
