using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class GetIOUTran_Base_PrintDataRt : BaseRt {

        [DataMember]
        public long pRowId { get; set; }

        [DataMember]
        public string pIsEnablePrintContractNo { get; set; }

        [DataMember]
        public bool pIsIOURefNo_AutoGen { get; set; }

        [DataMember]
        public string pExtLineGrp { get; set; }

    }
}
