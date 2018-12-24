using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {
    public class GetOpUsr_ByStrKeyListRt : BaseListRt {
        [DataMember]
        public string pOpUsrKeyLstData { get; set; }
    }
}
