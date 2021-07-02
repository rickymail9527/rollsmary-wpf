using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master
{

    [DataContract]
    public class UserListRt : BaseListRt
    {

        [DataMember]
        public string wLineGrp { get; set; }

        [DataMember]
        public string wUserGrp { get; set; }

        [DataMember]
        public string wUsrId { get; set; }

        [DataMember]
        public string wCName { get; set; }

        [DataMember]
        public string wRoleCd { get; set; }

        [DataMember]
        public string wDept { get; set; }

        [DataMember]
        public long RowID { get; set; }
        [DataMember]
        public string wStatus { get; set; }
    }
}