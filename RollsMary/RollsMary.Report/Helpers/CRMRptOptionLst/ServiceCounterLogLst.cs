using RollsMary.Base.Helpers;
using RollsMary.Report.CRMReportService;
using RollsMary.Report.Service;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Report.Helpers.CRMRptOptionLst {
    class ServiceCounterLogLst : OptionLstBase {
        public ServiceCounterLogLst() {
            if (Options == null) {
                var repository = new CRMReportRepository();
                var response = repository.GetServiceCounter(new GetServiceCounterRt() { pDefaultHotelCode = "", pRegion = "", pName = "", pStatus = ' ', bPageSize = int.MaxValue, bPageNum = 1 });
                if (response.msg.Equals("OK") && response.wLst.Count() > 0) {
                    Options = new List<Option>();
                    Options.AddRange(response.wLst.Select(item => new Option { Title = item.wName, Key = item.RowID.ToString() }));
                }
            }
        }
    }
}
