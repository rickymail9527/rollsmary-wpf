using System.Runtime.Serialization;
using RollsMary.Data.DataContext.CoreContext;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class LoginRp : BaseRp {
        //[DataMember]
        //public string bUsrId { get; set; }

        //[DataMember]
        //public long RowID { get; set; }

        //[DataMember]
        //public string wSysLang { get; set; }

        //[DataMember]
        //public string bToken { get; set; }

        //[DataMember]
        //public string wLineGrp { get; set; }

        //[DataMember]
        //public string wRoleCd { get; set; }

        //[DataMember]
        //public string bCageCodeIn { get; set; }

        //[DataMember]
        //public int wCompNo { get; set; }

        //[DataMember]
        //public bool RptUrlToken { get; set; }

        //[DataMember]
        //public string WebHostAddr { get; set; }

        [DataMember]
        public ProcessLoginResult ProcessLogin { get; set; }
    }
}