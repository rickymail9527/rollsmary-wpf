using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RollsMary.Settlement.SettlementService;

namespace RollsMary.Settlement.Model.Messages {
    public class EditDrinkBFTransferMessage: ModelBase {
        public long RowId { get; set; }
       
        public GetBFTranTransfer_ByRowIDResult pData { get; set; }
    }
}
