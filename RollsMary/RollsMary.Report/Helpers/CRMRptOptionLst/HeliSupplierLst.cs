using RollsMary.Base.Helpers;
using RollsMary.Report.Service;
using RollsMary.Share.Models;
using System.Linq;

namespace RollsMary.Report.Helpers.CRMRptOptionLst {
    public class HeliSupplierLst : OptionLstBase {
        public HeliSupplierLst() {
            if (Options == null) {
                Options = Utils.GetLookupList("HELICOPTER_BOOKING_LOCATION");

                var repository = new CRMReportRepository();
                var response = repository.GetTravelAgencyLst();
                if (response.msg.Equals("OK") && response.wRecordCount > 0) {
                    Options.AddRange(
                        response.wLst.Where(item => item.wStatus == 'A' && item.wIsHelicopter == 'Y')
                                .Select(result => new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() })
                    );
                }
            }
        }
    }
}
