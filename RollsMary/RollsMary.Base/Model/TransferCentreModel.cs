using RollsMary.Base.BaseService;
using RollsMary.Share.Models;
using System.Collections.ObjectModel;

namespace RollsMary.Base.Model {

    public class TransferCentreModel : ModelBase {

        public ObservableCollection<SetTransferCentreResult> TransferCentreResult { get; set; }

        public Share.Models.TransferModel pTM { get; set; }

        public Share.Models.TransferModelExtend pTME { get; set; }

        public string pGUID { get; set; }
        public bool IsByPassIVR { get; set; }

        public ObservableCollection<long> pDismissedPrintOutTranIDLst { get; set; }
    }
}