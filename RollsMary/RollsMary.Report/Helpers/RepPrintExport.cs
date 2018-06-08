using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Diagnostics;
using System.IO;

using RollsMary.Report.ReportService;
using RollsMary.Share.Global;
using RollsMary.Report.Service;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;

namespace RollsMary.Report.Helpers {
    public class RepPrintExport {
        public async static void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            ReportRepository _repository = new ReportRepository();
            try {
                GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == Share.Global.Constants.Strings.STR_OK) {
                    GetExcelExportRp _grp = await _repository.GetExcelExport(_rp.bToken);
                    if (_grp.pData == null)
                        throw new CustomException(Lang.global_msgNoRecord);
                    Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                }
                else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            }
            catch (Exception ex) {
                throw ex;
            }
        }

        public async void Call_ActiveReport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            ReportRepository _repository = new ReportRepository();
            try {
                GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == Share.Global.Constants.Strings.STR_OK) {
                    GetActiveRptRp _grp = await _repository.GetActiveReport(_rp.bToken);
                    if (_grp.pData == null)
                        throw new CustomException(Lang.global_msgNoRecord);
                    Open_Files(_grp.pData, pFunctionCd, ExportFileType.PDF, 0);
                }
                else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            }
            catch (CustomException _ce) {
                throw _ce;
            }
        }

        static void Open_Files(byte[] pReportArr, string pFunctionCd, ExportFileType pFilesType = ExportFileType.PDF, int filterRowNumber = 0) {
            try {
                // Get temp file name (%TEMP% path)
                string _pathTemp = Path.GetTempPath();
                // Get random file name without extension                
                string _extention = ".pdf";
                string _file = "Pdf";
                if (pFilesType.Equals(ExportFileType.EXCEL)) {
                    _extention = ".xlsx";
                    _file = "Xls";
                }
                if (!string.IsNullOrWhiteSpace(pFunctionCd))
                    _file = pFunctionCd + _file;
                else
                    _file += "Report";
                _file += "_" + DateTime.UtcNow.AddHours(8).ToString("yyyy_MM_dd_HH_mm_ss");
                // Get file path
                string _path = Path.Combine(_pathTemp, _file + _extention);

                File.WriteAllBytes(_path, pReportArr);

                Process _process = new Process();
                _process.StartInfo.FileName = _path;
                _process.Start();

            }
            catch (Exception ex) {
                throw;
            }
        }
    }
}

