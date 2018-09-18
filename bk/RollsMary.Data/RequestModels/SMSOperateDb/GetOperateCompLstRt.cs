using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class GetOperateCompLstRt : BaseListRt {

        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pIsSys { get; set; }

        [DataMember]
        public string pCompName { get; set; }
    }
}