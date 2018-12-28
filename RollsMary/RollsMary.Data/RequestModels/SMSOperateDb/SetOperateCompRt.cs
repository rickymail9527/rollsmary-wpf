using RollsMary.Data.DataContext.OperateContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class SetOperateCompRt : BaseRt {

        [DataMember]
        public List<GetOperateCompLstResult> pCompLst { get; set; }

        [DataMember]
        public char pActionType { get; set; } // I/U/D

        [DataMember]
        public int? pMainCompNo { get; set; }

        [DataMember]
        public string pNonceToken { get; set; }
    }
}