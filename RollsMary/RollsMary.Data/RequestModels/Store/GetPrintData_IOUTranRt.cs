using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Store {
    [DataContract]
    public class GetPrintData_IOUTranRt : BaseRt {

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
