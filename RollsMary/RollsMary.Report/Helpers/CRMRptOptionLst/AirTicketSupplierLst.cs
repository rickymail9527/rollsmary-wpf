using RollsMary.Base.Helpers;
using RollsMary.Report.Service;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Report.Helpers.CRMRptOptionLst {
    public class AirTicketSupplierLst : OptionLstBase {
        public AirTicketSupplierLst() {
            if (Options == null) {
                var repository = new CRMReportRepository();
                var response = repository.GetTravelAgencyLst();
                if (response.msg.Equals("OK") && response.wRecordCount > 0) {
                    Options = new List<Option> {
                        new Option { Title = string.Empty, Key = " " }
                    };
                    Options.AddRange(
                        response.wLst.Where(item => item.wStatus == 'A' && item.wIsAirTic == 'Y')
                                .Select(result => new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() })
                    );
                }
            }
        }
    }
}
