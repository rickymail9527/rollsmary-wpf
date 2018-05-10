using RollsMary.Base.Helpers;
using RollsMary.Report.CRMReportService;
using RollsMary.Report.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Report.Helpers.CRMRptOptionLst {
    public class PrivatePlaneSupplierLst : OptionLstBase {
        public PrivatePlaneSupplierLst() {
            if (Options == null) {
                Options = new List<Option> {
                   new NestOption { Title = string.Empty, Key = " " }
                };

                //travel
                {
                    var repository = new CRMReportRepository();
                    var response = repository.GetTravelAgencyList();
                    if (response.msg.Equals("OK") && response.wRecordCount > 0) {
                        Options.Add(
                            new NestOption {
                                Key = "TA",
                                Title = "TA - Travel Agency",
                                ComboBoxOptions = new List<Option> { new Option { Key = " ", Title = string.Empty } }.Union(
                                    response.wLst.Where(item => item.wIsAirTic == 'Y').OrderBy(item => item.wName)
                                                 .Select(item => new Option { Title = $"{item.wCode} - {item.wName}", Key = $"{item.RowID}" })).ToList()
                            });
                    }
                }

                //hotel
                {
                    var request = new GetHotel_ReportRt() {
                        pStatus = 'A',
                        bLangCd = LoginInfo.wUsrSysLang,
                        bPageNum = 1,
                        bPageSize = 999
                    };
                    var repository = new CRMReportRepository();
                    var response = repository.GetHotel(request);

                    if (response.msg.Equals("OK") && response.wRecordCount > 0) {
                        Options.Add(
                            new NestOption {
                                Key = "HO",
                                Title = "HO - Hotel",
                                ComboBoxOptions = new List<Option> { new Option { Key = " ", Title = string.Empty } }.Union(response.wLst.OrderBy(item => item.wName)
                                                          .Select(item => new Option { Title = $"{item.wCode} - {item.wName}", Key = $"{item.RowID}" })).ToList()
                            }
                        );
                    }
                }
            }
        }
    }
}
