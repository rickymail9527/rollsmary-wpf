using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Web.Models {
    /// <summary>
    /// 加這個Class，目前是為了WebApi Call  SetTransferCentre的時候，跟Base Project  Call Wcf一致.
    /// </summary>
    public class TransferCentreModel {
        public ObservableCollection<SetTransferCentreResult> TransferCentreResult { get; set; }

        public RollsMary.Share.Models.TransferModel pTM { get; set; }
    }
}