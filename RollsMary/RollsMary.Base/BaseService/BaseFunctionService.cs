using DevExpress.Xpf.Grid;
using GalaSoft.MvvmLight.Messaging;
using Newtonsoft.Json;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model.Messages;
using RollsMary.Base.View.Popup;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Report;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Windows.Controls;
using System.Windows.Data;

namespace RollsMary.Base.ViewModel {

    public partial class ViewModelBase : GalaSoft.MvvmLight.ViewModelBase, IDisposable {

        public void Base_Pop_Page(object pValue) {
            if (pValue == null) return;
            string _pPage = (pValue as object[])[0].ToString();
            string _pValue = (pValue as object[])[1].ToString();

            if (_pValue != "{DependencyProperty.UnsetValue}") {
                switch (_pPage) {
                    case "AgentSummary":
                    case "AgentData":
                        CreatePopup_AgentSummary(_pValue);
                        break;

                    case "IOURefNo":
                        if ((pValue as object[]).Count() > 2) {
                            if ((pValue as object[])[2].GetType() == typeof(GetTransferAllTranResult)) {
                                switch (((GetTransferAllTranResult)(pValue as object[])[2]).wTransferType) {
                                    case "CHIP":
                                        CreatePopup_Chip(_pValue);
                                        break;

                                    case "CAPITAL":
                                        CreatePopup_Capital(_pValue);
                                        break;

                                    case "IOU":
                                        CreatePopup_IOU(_pValue);
                                        break;

                                    case "SPIOU":
                                        CreatePopup_SIOU(_pValue);
                                        break;
                                }
                            } else {
                                if (_pValue.StartsWith("YS") || _pValue.StartsWith("FS")) {
                                    CreatePopup_SIOU(_pValue);
                                } else if (_pValue.StartsWith("HI")) {
                                    CreatePopup_Capital(_pValue);
                                } else {
                                    CreatePopup_IOU(_pValue);
                                }
                            }
                        } else {
                            if (_pValue.StartsWith("YS") || _pValue.StartsWith("FS")) {
                                CreatePopup_SIOU(_pValue);
                            } else {
                                CreatePopup_IOU(_pValue);
                            }
                        }

                        //if (_pValue.StartsWith("YS") || _pValue.StartsWith("FS")) {
                        //    CreatePopup_SIOU(_pValue);
                        //} else if (_pValue.StartsWith("D")) {
                        //    CreatePopup_Chip(_pValue);
                        //} else if (_pValue.StartsWith("MI") || _pValue.StartsWith("HI")) {
                        //    CreatePopup_Capital(_pValue);
                        //} else {
                        //    CreatePopup_IOU(_pValue);
                        //}

                        break;
                }
            } else {
                // List View not include that field.
            }
        }

        /// <summary>
        /// 如果不更改DataSourece，只是Export ListView的，ViewModel不用加Run_ListViewExportCommand
        /// </summary>
        protected void Base_ListViewExport<T>(object pListView) where T : class {
            if (pListView is ListView) {
                if (((ListView)pListView).Items.Count > 0) {
                    Share.Helper.Report.ExportToExcel.ExportFromListView<T>(pListView as ListView);
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            }
        }

        protected void Base_ListViewExport<T>(object pListView, object pItemsSource) where T : class {
            if (pListView is ListView) {
                if (((ListView)pListView).Items.Count > 0) {
                    Share.Helper.Report.ExportToExcel.ExportFromListView<T>(pListView as ListView, pItemsSource);
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            }
        }

        public async Task<GetAgentTreeRp> GetAgentTree(string wAgentCodeIn, char pShowSelf = 'N') {
            GetAgentTreeRp _rtn = await _repository.GetAgentTreeAsync(new GetAgentTreeRt_Base() { pAgentCodeIn = wAgentCodeIn, pShowSelf = pShowSelf });
            return _rtn;
        }

        public async Task<SetUserEnquiryLogRp> SetUserEnquiryLog(UserEnquiryType pUserEnquiryType, string pActionType, string pFunctionCd = "", CommandLst pCommand = CommandLst.ResetCommand) {
            long _UserRID = UpdateUserRid ?? 0;
            long _AuthID = UpdateAuthRid ?? 0;
            if (pActionType == "Login") {
                _UserRID = LoginInfo.wUserRid ?? 0;
            }

            bool _IsExportExcel = false;
            switch (pCommand) {
                case CommandLst.ExportExcel1Command:
                case CommandLst.ExportExcel2Command:
                case CommandLst.ExportExcel3Command:
                case CommandLst.ExportExcel4Command:
                    _IsExportExcel = true;
                    break;
            }


            List<Share.Models.UserEnquiryLogModel> InsertLst = new List<Share.Models.UserEnquiryLogModel>(){
                    new Share.Models.UserEnquiryLogModel(){
                        wRecordType = pUserEnquiryType.ToString()
                        ,wComputerName = Share.Global.LoginInfo.wMachineName
                        ,wAgentCodeIn = string.IsNullOrEmpty(__PageAgentCodeIn) ? __EnquiryAgentCodeIn : __PageAgentCodeIn
                        ,wPage = FunctionCd
                        ,wPageName = pFunctionCd
                        ,wAction = _IsExportExcel ? "EXPORT_EXCEL" : pActionType
                        ,wImgType = ""
                        ,wCompNo = Share.Global.LoginInfo.wCompMainNo
                        ,wUserRID = _UserRID
                        ,wDateTime = DateTime.UtcNow.AddHours(8)
                        ,wMacAddress = Share.Global.SysInfo.MacAddress
                        ,wActionDesc = SearchStr
                    }
            };


            if (_AuthID > 0) {
                InsertLst.Add(
                    new Share.Models.UserEnquiryLogModel() {
                        wRecordType = pUserEnquiryType.ToString()
                        , wComputerName = Share.Global.LoginInfo.wMachineName
                        , wAgentCodeIn = string.IsNullOrEmpty(__PageAgentCodeIn) ? __EnquiryAgentCodeIn : __PageAgentCodeIn
                        , wPage = FunctionCd
                        , wPageName = pFunctionCd
                        , wAction = _IsExportExcel ? "EXPORT_EXCEL" : pActionType
                        , wImgType = ""
                        , wCompNo = Share.Global.LoginInfo.wCompMainNo
                        , wUserRID = _AuthID
                        , wDateTime = DateTime.UtcNow.AddHours(8)
                        , wMacAddress = Share.Global.SysInfo.MacAddress
                        , wActionDesc = "授權人 " + SearchStr
                    });
            }

            SetUserEnquiryLogRp _rtn = await _repository.SetUserEnquiryLogAsync(new SetUserEnquiryLogRt() {
                bActionType = 'I',
                bMainCompNo = Share.Global.LoginInfo.wCompMainNo,
                pLst = InsertLst.ToArray()
            });
            return _rtn;
        }

        public async Task<GetAgentRelation_DisplayRp> GetAgentRelation_Display(string pAgentCodeIn, Char pOtherAgent) {
            GetAgentRelation_DisplayRp _rtn = await _repository.GetAgentRelation_DisplayAsync(new GetAgentRelationRt() { pAgentCodeIn = pAgentCodeIn, pOtherAgent = pOtherAgent });
            return _rtn;
        }

        public async Task<List<Share.Models.Option>> GetAgentLabel_CreditControl(string pAgentCodeIn) {
            List<Share.Models.Option> _rtn = null;

            GetAgentLabelRp _u = await _repository.GetAgentLabelAsync(new GetAgentLabelRt() { pAgentCodeIn = pAgentCodeIn, pDept = LoginInfo.wDept });

            if (_u.wRecordCount > 0) {
                List<Share.Models.Option> _tmpLabelList = new List<Share.Models.Option>(Share.Global.Func.Get_ValueSource("CCCONTACTLABEL", false, 'N'));

                foreach (var item in _u.wLst) {
                    if (_tmpLabelList.Where(q => q.Key == item.wLabel).Any()) {
                        _tmpLabelList.Where(q => q.Key == item.wLabel).FirstOrDefault().IsSelected = true;
                    }
                }
                _rtn = new List<Share.Models.Option>();
                _rtn.AddRange(_tmpLabelList.Where(q => q.IsSelected == true));
            }

            return _rtn;
        }

        protected void Open_Files(byte[] pReportArr, string pFunctionCd, ExportFileType pFilesType = ExportFileType.PDF, int filterRowNumber = 0) {
            DateTime _dtOpen = DateTime.Now;
            try {
                // Get temp file name (%TEMP% path)
                Messenger.Default.Send(new UpdateExportLocationMessage { pFrom = "Open_Files" });

                string _pathTemp = Path.GetTempPath();
                // Get random file name without extension
                string _extention = ".pdf";
                string _file = "Pdf";

                switch (pFilesType) {
                    case ExportFileType.EXCEL:
                        _extention = ".xlsx";
                        _file = "Xls";
                        break;
                    case ExportFileType.DOC:
                        _extention = ".doc";
                        _file = "Doc";
                        break;
                    case ExportFileType.DOCX:
                        _extention = ".docx";
                        _file = "Docx";
                        break;
                    case ExportFileType.OTHER:
                        _extention = ".jpeg";
                        _file = "Jpeg";
                        break;
                }
                if (!string.IsNullOrWhiteSpace(pFunctionCd)) {
                    _file = Utils.GetResourceManager().GetString("type" + pFunctionCd + "_Report");
                    if (_file == null) {
                        _file = Utils.GetLangByKey("type" + pFunctionCd + "_Core");
                    }
                    //remove invalid char for file name
                    Regex rgx = new Regex("[\\/:*?\"<>|]");
                    _file = rgx.Replace(_file, "");
                } else {
                    _file += "Report";
                }
                _file += "_" + DateTime.Now.ToString("yyyy_MM_dd_HH_mm_ss");
                // Get file path
                string _path = Path.Combine(_pathTemp, _file + _extention);
                bool _isDueMonitor = Func.IsDueMonitor();

                File.WriteAllBytes(_path, pReportArr);

                Process _process = new Process();
                if (_isDueMonitor && pFilesType.Equals(ExportFileType.EXCEL)) {
                    _process.StartInfo.FileName = "Excel.exe";
                    _process.StartInfo.Arguments = "\"" + _path + "\"";
                } else {
                    _process.StartInfo.FileName = _path;
                }

                // handle dual monitor 問題,open popup 同 excel 要係 Rollsmary App 同一個 monitor
                if (_isDueMonitor) {
                    _process.Start();
                    System.Threading.Thread.Sleep(500);
                    try {
                        int _x = SysInfo.RollsMaryLocationLeft;
                        int _y = SysInfo.RollsMaryLocationTop;
                        int _width = SysInfo.RollsMaryLocationWidth;
                        int _height = SysInfo.RollsMaryLocationHeight;

                        if (pFilesType.Equals(ExportFileType.EXCEL)) {
                            _process.WaitForInputIdle(650);
                            IntPtr id = _process.MainWindowHandle;
                            if (id != null) {
                                Func.SetActiveWindow(_process.MainWindowHandle);
                                System.Threading.Thread.Sleep(90);
                                Func.MoveWindow(_process.MainWindowHandle, _x, _y, _width, _height, true);
                            }
                        } else {
                            foreach (Process _p in Process.GetProcessesByName("AcroRd32")) {
                                if (_p.StartTime > _dtOpen) {
                                    _process.WaitForInputIdle(650);
                                    IntPtr _id = _p.MainWindowHandle;
                                    if (_id != null) {
                                        Func.SetActiveWindow(_process.MainWindowHandle);
                                        System.Threading.Thread.Sleep(90);
                                        Func.MoveWindow(_id, _x, _y, _width, _height, true);
                                    }
                                }
                            }
                        }
                    } catch (Exception _ex) {
                        LogFatal(_ex.Message);
                    }
                } else {
                    _process.Start();
                }
            } catch (Exception e) {
                throw;
            }
        }

        public async Task<GetDocumentByCategoryTypeRp> GetDocumentByCategoryTypeAsync(GetDocumentByCategoryTypeRt pRt) {
            return await _repository.GetDocumentByCategoryTypeAsync(pRt);
        }

        public SetDocumentRp SetDocument(SetDocumentRt pSetDocumentRt) {
            return _repository.SetDocument(pSetDocumentRt);
        }

        public async Task<GetCardCodeRp> GetCardCode(GetCardCodeRt pRt) {
            GetCardCodeRp _u = await _repository.GetCardCodeAsync(pRt);
            return _u;
        }

        protected bool DoValidation(Dictionary<string, bool> rules) {
            var msg = new System.Text.StringBuilder();
            foreach (var rule in rules) {
                if (rule.Value) {
                    msg.AppendLine(rule.Key);
                }
            }

            if (msg.Length > 0) {
                var s = msg.ToString().Remove(msg.ToString().LastIndexOf(Environment.NewLine));
                ShowMessage(DialogType.Caution, s);
                return false;
            } else {
                return true;
            }
        }

        protected bool CheckRollingIsAllowToUseThisFunction() {
            //舊版 Rollex\Helpers\AcsShared.cs-->NotAllowToUseThisFunction
            if (LoginInfo.wNotForRolling == "Y") {
                Messenger.Default.Send<MessengerAction>(MessengerAction.RETURN_LASTVIEW);
                return false;
            }
            return true;
        }

        protected async Task BaseSinglePrint(long rowId, string transferType) {
            //TransferType
            //CASH,
            //CHIP,           //  B    |  I
            //IOU,            //  IOU  |  CH
            //SPIOU,          //  F    |  Y

            //CAPITAL,        //M | H
            //CUSTCHIP        // TB
            var __isEnableCashPrintContractNo = SysInfo.GetLoginInfoSysParam("IS_ENABLE_PRINT_CASHCONTRACTNO");
            var __isIOURefNo_AutoGen = (SysInfo.GetLoginInfoCtrlParam("IS_AUTOGEN_IOU_REFNO" +
                                       (LoginInfo.wExtLineGrp.Contains('|' + LoginInfo.wLineGrp + '|') ? '_' + LoginInfo.wLineGrp : "")) ?? "N") == "Y";
            var tableName = "";
            PrintMessageBase printObj = null;
            switch (transferType) {
                case "CHIP":
                    GetChipTran_Base_ByRowIDResultRp _u = await _repository.GetChipTran_Base_ByRowID(rowId);
                    GetChipTran_Base_ByRowIDResult _printObjData = null;
                    if (_u.msg == "OK" && _u.wResult != null) {
                        _printObjData = _u.wResult;
                    } else {
                        return;
                    }

                    if (_printObjData.wType == 'I') {//存單
                        if (_printObjData.wRefNo.Contains("D") && _printObjData.wRefNo.Contains("DA") != true) {
                        } else {
                            _printObjData.wRefNo = "";
                        }

                        printObj = new PrintMessageBase() {
                            RowID = -1,
                            wCompGroupID = LoginInfo.wCompGroupID,
                            wCompNo = LoginInfo.wCompNo,
                            wCageCodeIn = LoginInfo.wCageCodeIn,
                            wLineGrp = LoginInfo.wLineGrp,
                            wTableName = "ChipTran",
                            wSource = _printObjData,
                            wPrinterName = LoginInfo.wPrinterIOU
                        };
                    } else {//存卡
                        if (_printObjData.wStoreType == "STORE_C" || _printObjData.wStoreType == "WIN") {
                            GetChipTran_Base_ByGuidRp _rp = await _repository.GetChipTran_Base_ByGuid(new GetChipTran_Base_ByGuidRt() {
                                RowID = rowId,
                                pGuid = _printObjData.wGuid
                            });
                            _printObjData.wCashChip = _rp.wSumCashChip;//存卡如果同時存在STORE_C 和 WIN的時候打印時金額要為總額
                            _printObjData.wGrpTotAmt_Cash = _rp.wGrpTotAmt_Cash;
                            _printObjData.wLocGrpTotAmt_Cash = _rp.wLocGrpTotAmt_Cash;

                            _printObjData.wTxtGrpTotAmt_Cash = String.Format("{0}:{1:#,##0.####}{2}", Lang.txtChipTranCompanyTotalAmount, _rp.wGrpTotAmt_Cash / 10000, Lang.tenk);
                        }
                        printObj = new PrintMessageBase() {
                            RowID = -1,
                            wCompGroupID = LoginInfo.wCompGroupID,
                            wCompNo = LoginInfo.wCompNo,
                            wCageCodeIn = LoginInfo.wCageCodeIn,
                            wLineGrp = LoginInfo.wLineGrp,
                            wTableName = "ChipTranReceipt",
                            wSource = _printObjData,
                            wPrinterName = LoginInfo.wPrinterIOU
                        };
                    }
                    break;

                case "CAPITAL":
                    GetCapitalTran_Base_ByRowIDResultRp _u2 = await _repository.GetCapitalTran_Base_ByRowID(rowId);
                    GetCapitalTran_Base_ByRowIDResult _printCapitalData = null;
                    if (_u2.msg == "OK" && _u2.wResult != null) {
                        _printCapitalData = _u2.wResult;
                    } else {
                        return;
                    }

                    if (_printCapitalData.wType == 'M' || _printCapitalData.wType == 'H') {
                        if (_printCapitalData.wCompNo == 60) {
                            tableName = "CapitalTran_Wynn";
                        } else {
                            tableName = "CapitalTran";
                        }
                    } else {
                        tableName = "CapitalTranReceipt";
                    }
                    printObj = new PrintMessageBase() {
                        RowID = -1,
                        wCompGroupID = LoginInfo.wCompGroupID,
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wLineGrp = LoginInfo.wLineGrp,
                        wTableName = tableName,
                        wSource = _printCapitalData,
                        wPrinterName = LoginInfo.wPrinterIOU
                    };
                    break;

                case "IOU":
                    var printObject = new GetIOUTran_Base_PrintDataResult();

                    var rt = new GetIOUTran_Base_PrintDataRt() {
                        pRowId = rowId,
                        pIsEnablePrintContractNo = __isEnableCashPrintContractNo,
                        pIsIOURefNo_AutoGen = true,
                        pExtLineGrp = ""
                    };
                    GetIOUTran_Base_PrintDataResultRp _u3 = await _repository.GetIOUTran_Base_PrintData(rt);
                    if (_u3.msg == "OK") {
                        printObject = _u3.wResult;
                    } else {
                        return;
                    }

                    //tableName = (printObject.wCompLocationGrp == "aust01" || printObject.wCompLocationGrp == "aust02") ? "Marker_Aust" : "Marker";

                    switch (printObject.wCompLocationGrp) {
                        case "aust01":
                        case "aust02":
                            tableName = "Marker_Aust";
                            break;
                        case "kor01":
                            tableName = "Marker_korea";
                            break;
                        case "mac01": //OP#32559
                            tableName = "Marker_Cage";
                            break;
                        default:
                            tableName = "Marker";
                            break;
                    }

                    //澳洲還單
                    tableName = ((printObject.wCompLocationGrp == "aust01" || printObject.wCompLocationGrp == "aust02") && printObject.wTranType.Substring(printObject.wTranType.Length - 1).Equals("R")) ? "Return_Aust" : tableName;

                    //只回息
                    tableName = (printObject.wPenaltyRtnAmountHKD ?? 0) > 0 && printObject.wOriginalAmount == 0 ? "Marker_Return" : tableName;

                    //2018-10-22 OP#21891 星際場館Marker單更改
                    string[] __MarkerCagePrintList = { "1000000001", "2100000001", "2900000001" };//暫時只有星際、銀河1、銀河2需要
                    if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_PRINT_MARKER_CAGE", "") == "Y" && tableName == "Marker" && __MarkerCagePrintList.Contains(printObject.wCageCodeIn)) {
                        tableName = "Marker_Cage";
                    }

                    //OP#32559
                    List<string> __WynnJoliList = new List<string> {
                        "1800000001"
                    };
                    if (__WynnJoliList.Contains(printObject.wCageCodeIn)) {
                        tableName = "Marker_Wynn";
                    }

                    //OP#32559
                    List<string> __OchoGroupCompList = new List<string> {
                        "4000000001"
                    };
                    if (__OchoGroupCompList.Contains(printObject.wCageCodeIn)) {
                        tableName = "Marker_OCHO";
                    }

                    List<string> __WynnReturnList = new List<string> {
                        "6100000001"
                    };

                    //OP#32727
                    if (_u3.wResult.wTranType.Contains("R") && printObject.wCompLocationGrp == "mac01") {
                        tableName = "Marker_Return_Mac";
                    }

                    //OP#32632
                    if (__WynnJoliList.Contains(printObject.wCageCodeIn) && _u3.wResult.wTranType.Contains("R")) {
                        tableName = "Marker_Return_WynnJoli";
                    }

                    //OP#32632
                    if (__OchoGroupCompList.Contains(printObject.wCageCodeIn) && _u3.wResult.wTranType.Contains("R")) {
                        tableName = "Marker_Return_OCHO";
                    }

                    //OP#32727
                    if (__WynnReturnList.Contains(printObject.wCageCodeIn) && _u3.wResult.wTranType.Contains("R")) {
                        tableName = "Marker_Return_Wynn";
                    }

                    //tableName = printObject.wAmount == 0 ? "Marker_Return" : tableName;
                    printObj = new PrintMessageBase() {
                        RowID = -1,
                        wCompGroupID = LoginInfo.wCompGroupID,
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wLineGrp = LoginInfo.wLineGrp,
                        wTableName = tableName,
                        wSource = printObject,
                        wPrinterName = LoginInfo.wPrinterIOU
                    };

                    //同時回息回M
                    if ((printObject.wPenaltyRtnAmountHKD ?? 0) > 0 && printObject.wOriginalAmount > 0) {
                        CreatePopup(typeof(PrintLayoutView), "PrintLayout", new ModelBase() { bData = printObj });

                        printObj = new PrintMessageBase() {
                            RowID = -1,
                            wCompGroupID = LoginInfo.wCompGroupID,
                            wCompNo = LoginInfo.wCompNo,
                            wCageCodeIn = LoginInfo.wCageCodeIn,
                            wLineGrp = LoginInfo.wLineGrp,
                            wTableName = "Marker_Return",
                            wSource = printObject,
                            wPrinterName = LoginInfo.wPrinterIOU
                        };
                    }


                    break;

                case "SPIOU":
                    GetSpecialIOUTran_Base_PrintDataResultRp _u4 = await _repository.GetSpecialIOUTran_Base_PrintData(new GetIOUTran_Base_PrintDataRt() {
                        pRowId = rowId,
                        pIsEnablePrintContractNo = __isEnableCashPrintContractNo,
                        pIsIOURefNo_AutoGen = true,
                        pExtLineGrp = ""
                    });
                    if (_u4.msg != "OK") {
                        return;
                    }

                    if (_u4.wResult.wTranType.Contains("R") || (_u4.wResult.wPenaltyRtnAmount ?? 0) > 0) {
                        _u4.wResult.wIOUType = "SPIOU";
                        tableName = "Marker_Return";
                    } else {
                        tableName = "SpecialMarker";
                    }

                    if ((_u4.wResult.wCompLocationGrp == "aust01" || _u4.wResult.wCompLocationGrp == "aust02") && _u4.wResult.wTranType.Contains("R"))
                        tableName = "Return_Aust";

                    printObj = new PrintMessageBase() {
                        RowID = -1,
                        wCompGroupID = LoginInfo.wCompGroupID,
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wLineGrp = LoginInfo.wLineGrp,
                        wTableName = tableName,
                        wSource = _u4.wResult,
                        wPrinterName = LoginInfo.wPrinterIOU
                    };


                    break;
                default:
                    break;
            }
            CreatePopup(typeof(PrintLayoutView), "PrintLayout", new ModelBase() { bData = printObj });
        }

        protected async Task BaseSPIOUPrint(List<long> rowIdList) {
            string __isEnableCashPrintContractNo = SysInfo.GetLoginInfoSysParam("IS_ENABLE_PRINT_CASHCONTRACTNO");
            PrintMessageBase printObj = null;
            List<string> wAgentCode = new List<string>();
            List<string> wAgentCName = new List<string>();
            List<string> wTxtPenaltyM = new List<string>();
            List<string> wTxtRemark = new List<string>();
            List<string> wRefNo = new List<string>();
            List<string> wBorrower = new List<string>();


            GetSpecialIOUTran_Base_PrintDataResult _printObjData = new GetSpecialIOUTran_Base_PrintDataResult();
            _printObjData.wAmount = 0;
            for (int i = 0; i < rowIdList.Count(); i++) {
                GetSpecialIOUTran_Base_PrintDataResultRp _p = await _repository.GetSpecialIOUTran_Base_PrintData(new GetIOUTran_Base_PrintDataRt() {
                    pRowId = rowIdList[i],
                    pIsEnablePrintContractNo = __isEnableCashPrintContractNo,
                    pIsIOURefNo_AutoGen = true,
                    pExtLineGrp = ""
                });

                GetSpecialIOUTran_Base_PrintDataResult _tempObjData = null;
                if (_p.msg == "OK" && _p.wResult != null) {
                    if ((_p.wResult.wTranType.Contains("R") || (_p.wResult.wPenaltyRtnAmount ?? 0) > 0) || ((_p.wResult.wCompLocationGrp == "aust01" || _p.wResult.wCompLocationGrp == "aust02") || _p.wResult.wCompLocationGrp.Equals("R"))) {
                        continue;
                    }

                    _tempObjData = _p.wResult;
                    //合併
                    _printObjData.wTotPenaltyRtn += _tempObjData.wTotPenaltyRtn;
                    _printObjData.wAmount += _tempObjData.wAmount;
                    _printObjData.wCurDateTime = _tempObjData.wCurDateTime;

                    if (!wTxtPenaltyM.Contains(_tempObjData.wTxtPenaltyM)) {
                        wTxtPenaltyM.Add(_tempObjData.wTxtPenaltyM);
                    }

                    if (!wTxtRemark.Contains(_tempObjData.wRemark)) {
                        wTxtRemark.Add(_tempObjData.wRemark);
                    }

                    if (!wRefNo.Contains(_tempObjData.wRefNo)) {
                        wRefNo.Add(_tempObjData.wRefNo);
                    }

                    if (!wAgentCode.Contains(_tempObjData.wAgentCode)) {
                        wAgentCode.Add(_tempObjData.wAgentCode);
                    }
                    if (!wAgentCName.Contains(_tempObjData.wAgentCName)) {
                        wAgentCName.Add(_tempObjData.wAgentCName);
                    }
                    if (!wBorrower.Contains(_tempObjData.wBorrower)) {
                        wBorrower.Add(_tempObjData.wBorrower);
                    }
                } else {
                    return;
                }
            }

            _printObjData.wAgentCode = string.Join(",", wAgentCode);
            _printObjData.wAgentCName = string.Join(",", wAgentCName);
            _printObjData.wRemark = string.Join(",", wTxtRemark);
            _printObjData.wRefNo = string.Join(",", wRefNo);
            _printObjData.wBorrower = string.Join(",", wBorrower);



            printObj = new PrintMessageBase() {
                RowID = -1,
                wCompGroupID = LoginInfo.wCompGroupID,
                wCompNo = LoginInfo.wCompNo,
                wCageCodeIn = LoginInfo.wCageCodeIn,
                wLineGrp = LoginInfo.wLineGrp,
                wTableName = "OperateMarkerReceipt",
                wSource = _printObjData,
                wPrinterName = LoginInfo.wPrinterIOU
            };

            CreatePopup(typeof(PrintLayoutView), "PrintLayout", new ModelBase() { bData = printObj });
        }

        /// <summary>
        /// For Task #14060  合併 存錢 & 贏錢 Printout (OP#1325)
        /// 在綜合理財中, 提/存 存卡時, 有可能有兩條record, 但係係同一筆交易, 列印時, internal唔印外, 要做grouping 1, agentcodein, 2, wTranType, 3, currcode, 做合併列印, Sum(wCashChip), Max(wRemark)
        /// </summary>
        /// <param name="rowIdList"></param>
        /// <returns></returns>
        protected async Task BaseChipsPrint(List<long> rowIdList) {
            PrintMessageBase printObj = null;
            GetChipTran_Base_ByRowIDResultRp _u = await _repository.GetChipTran_Base_ByRowID(rowIdList[0]);
            GetChipTran_Base_ByRowIDResult _printObjData = null;
            if (_u.msg == "OK" && _u.wResult != null) {
                _printObjData = _u.wResult;
            } else {
                return;
            }
            for (int i = 1; i < rowIdList.Count(); i++) {
                GetChipTran_Base_ByRowIDResultRp _p = await _repository.GetChipTran_Base_ByRowID(rowIdList[i]);
                GetChipTran_Base_ByRowIDResult _tempObjData = null;
                if (_p.msg == "OK" && _p.wResult != null) {
                    _tempObjData = _p.wResult;
                    //合併
                    _printObjData.wCashChip += _tempObjData.wCashChip;
                    if (i == rowIdList.Count() - 1) {
                        _printObjData.wGrpTotAmt_Cash = _p.wResult.wGrpTotAmt_Cash;
                        _printObjData.wTxtGrpTotAmt_Cash = _p.wResult.wTxtGrpTotAmt_Cash;
                    }
                } else {
                    return;
                }
            }

            printObj = new PrintMessageBase() {
                RowID = -1,
                wCompGroupID = LoginInfo.wCompGroupID,
                wCompNo = LoginInfo.wCompNo,
                wCageCodeIn = LoginInfo.wCageCodeIn,
                wLineGrp = LoginInfo.wLineGrp,
                wTableName = "ChipTranReceipt",
                wSource = _printObjData,
                wPrinterName = LoginInfo.wPrinterIOU
            };

            CreatePopup(typeof(PrintLayoutView), "PrintLayout", new ModelBase() { bData = printObj });
        }
        /// <summary>
        /// For Task #14060  合併 存錢 & 贏錢 Printout (OP#1325)
        /// 在綜合理財中, 提/存 存卡時, 有可能有兩條record, 但係係同一筆交易, 列印時, internal唔印外, 要做grouping 1, agentcodein, 2, wTranType, 3, currcode, 做合併列印, Sum(wCashChip), Max(wRemark)
        /// 需要計算TRAN
        /// </summary>
        /// <param name="rowIdList"></param>
        /// <returns></returns>
        protected async Task BaseChipsPrint_TranType(List<long> rowIdList) {
            PrintMessageBase printObj = null;
            GetChipTran_Base_ByRowIDResultRp _u = await _repository.GetChipTran_Base_ByRowID(rowIdList[0]);
            GetChipTran_Base_ByRowIDResult _printObjData = null;
            if (_u.msg == "OK" && _u.wResult != null) {
                _printObjData = _u.wResult;
            } else {
                return;
            }

            decimal _CashChip = 0;

            for (int i = 0; i < rowIdList.Count(); i++) {
                GetChipTran_Base_ByRowIDResultRp _p = await _repository.GetChipTran_Base_ByRowID(rowIdList[i]);
                GetChipTran_Base_ByRowIDResult _tempObjData = null;
                if (_p.msg == "OK" && _p.wResult != null) {
                    _tempObjData = _p.wResult;
                    //合併

                    if (_tempObjData.wTranType == "CR") {
                        _CashChip -= _tempObjData.wCashChip;
                    } else {
                        _CashChip += _tempObjData.wCashChip;
                    }


                    if (i == rowIdList.Count() - 1) {
                        _printObjData.wGrpTotAmt_Cash = _p.wResult.wGrpTotAmt_Cash;
                        _printObjData.wTxtGrpTotAmt_Cash = _p.wResult.wTxtGrpTotAmt_Cash;
                    }
                } else {
                    return;
                }
            }

            if (_CashChip != 0) {

                if (_CashChip < 0) {
                    _printObjData.wTxtWithdraw = Lang.ChipTranTranTypeCR;
                } else {
                    _printObjData.wTxtWithdraw = "";
                }
                _printObjData.wCashChip = Math.Abs(_CashChip);

                printObj = new PrintMessageBase() {
                    RowID = -1,
                    wCompGroupID = LoginInfo.wCompGroupID,
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wLineGrp = LoginInfo.wLineGrp,
                    wTableName = "ChipTranReceipt",
                    wSource = _printObjData,
                    wPrinterName = LoginInfo.wPrinterIOU
                };

                CreatePopup(typeof(PrintLayoutView), "PrintLayout", new ModelBase() { bData = printObj });
            }
        }

        /// <summary>
        /// 最後會Close 當前Window
        /// </summary>
        /// <param name="list"></param>
        protected async void BasePrint(IEnumerable<SetTransferCentreResult> list) {
            try {
                if (list == null || list.Count() == 0) {
                    return;
                }

                //For Task #14060  合併 存錢 & 贏錢 Printout (OP#1325)
                List<long> _chipRowIdLst = new List<long>();
                if (list.Where(s => s.wTransferType == "CHIP" && s.wType != "I" && s.wIsInternalTran == 'N' && s.wPrtPage == 1).Count() >= 2) {
                    //要做grouping 1, agentcodein, 2, wTranType, 3, currcode
                    var _groupList =
                        (from t in
                        list.Where(s => s.wTransferType == "CHIP" && s.wType != "I" && s.wIsInternalTran == 'N' && s.wPrtPage == 1)
                         group t by new { t.wTranAgentCodeIn, t.wTranType, t.wCurrCode }
                        into grp
                         select new {
                             grp.Key.wTranAgentCodeIn,
                             grp.Key.wTranType,
                             grp.Key.wCurrCode,
                             wCount = grp.Count()
                         });

                    //大于=2才合併
                    var _groupListPrint = _groupList.Where(s => s.wCount >= 2).ToList();
                    if (_groupListPrint != null && _groupListPrint.Count() > 0) {
                        foreach (var item in _groupListPrint) {
                            List<long> _tempRowIdLst = list.Where(s => s.wTransferType == "CHIP" && s.wType != "I" && s.wIsInternalTran == 'N' && s.wPrtPage == 1 && s.wTranAgentCodeIn == item.wTranAgentCodeIn && s.wTranType == item.wTranType && s.wCurrCode == item.wCurrCode).Select(s => s.RowID ?? 0).ToList();
                            _chipRowIdLst.AddRange(_tempRowIdLst);
                            await BaseChipsPrint(_tempRowIdLst);
                        }
                    }
                }

                //For Task #19999 多M單 group Print Out (OP#1337)
                List<long> _IOURowIdLst = new List<long>();
                if (list.Where(s => new string[] { "IOU", "SPIOU" }.Contains(s.wTransferType) && s.wIsInternalTran == 'N' && s.wPrtPage == 1).Count() >= 2) {
                    GetIOUTran_Base_GroupIOURp _u = _repository.GetIOUTran_Base_GroupIOU(new GetIOUTran_Base_GroupIOURt() { pRowIDCSV = string.Join(",", list.Where(s => new string[] { "IOU", "SPIOU" }.Contains(s.wTransferType) && s.wIsInternalTran == 'N' && s.wPrtPage == 1).Select(s => s.RowID)) });

                    foreach (var item in _u.wLst) {
                        if (_u.wLst.Where(q => q.wGuid == item.wGuid).Count() > 1 && !_IOURowIdLst.Contains(item.RowID ?? 0)) {
                            foreach (var groupitem in _u.wLst.Where(q => q.wGuid == item.wGuid).ToList()) {
                                _IOURowIdLst.Add(groupitem.RowID ?? 0);
                            }
                            string _wTransferType = list.Where(x => x.wIsInternalTran == 'N' && x.wPrtPage == 1 && x.RowID == item.RowID).FirstOrDefault().wTransferType;
                            await BaseSinglePrint(item.RowID ?? 0, _wTransferType);
                        }
                    }
                }

                foreach (var item in list.Where(x => x.wIsInternalTran == 'N' && x.wPrtPage == 1)) {
                    if (!_chipRowIdLst.Contains(item.RowID ?? 0) && !_IOURowIdLst.Contains(item.RowID ?? 0)) {
                        await BaseSinglePrint(item.RowID ?? 0, item.wTransferType);
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            } finally {
                Run_CloseCommand(true);
            }

        }

        protected async void BasePrint(string pGuid, bool pClose = true) {
            try {

                GetTransferAllTran_PrintRp _p = await _repository.GetTransferAllTran_PrintAsync(new GetByGUIDRt() { pGuid = pGuid });
                List<GetTransferAllTran_PrintResult> list = new List<GetTransferAllTran_PrintResult>() { };
                list = _p.wLst.ToList();

                if (list == null || list.Count() == 0) {
                    return;
                }

                //For Task #14060  合併 存錢 & 贏錢 Printout (OP#1325)
                List<long> _chipRowIdLst = new List<long>();
                if (list.Where(s => s.wTransferType == "CHIP" && s.wType != "I" && s.wIsInternal == "N" && s.wPrtPage == 1).Count() >= 2) {
                    //要做grouping 1, agentcodein, 2, wTranType, 3, currcode
                    var _groupList =
                        (from t in
                        list.Where(s => s.wTransferType == "CHIP" && s.wType != "I" && s.wIsInternal == "N" && s.wPrtPage == 1)
                         group t by new { t.wAgentCodeIn, t.wCurrCode }
                        into grp
                         select new {
                             grp.Key.wAgentCodeIn,
                             grp.Key.wCurrCode,
                             wCount = grp.Count()
                         });

                    //大于=2才合併
                    var _groupListPrint = _groupList.Where(s => s.wCount >= 2).ToList();
                    if (_groupListPrint != null && _groupListPrint.Count() > 0) {
                        foreach (var item in _groupListPrint) {
                            List<long> _tempRowIdLst = list.Where(s => s.wTransferType == "CHIP" && s.wType != "I" && s.wIsInternal == "N" && s.wPrtPage == 1 && s.wAgentCodeIn == item.wAgentCodeIn && s.wCurrCode == item.wCurrCode).Select(s => s.RowID).ToList();
                            _chipRowIdLst.AddRange(_tempRowIdLst);
                            await BaseChipsPrint_TranType(_tempRowIdLst);
                        }
                    }
                }

                //For Task #19999 多M單 group Print Out (OP#1337)
                List<long> _IOURowIdLst = new List<long>();
                if (list.Where(s => new string[] { "IOU", "SPIOU" }.Contains(s.wTransferType) && s.wIsInternal == "N" && s.wPrtPage == 1).Count() >= 2) {
                    GetIOUTran_Base_GroupIOURp _u = _repository.GetIOUTran_Base_GroupIOU(new GetIOUTran_Base_GroupIOURt() { pRowIDCSV = string.Join(",", list.Where(s => new string[] { "IOU", "SPIOU" }.Contains(s.wTransferType) && s.wIsInternal == "N" && s.wPrtPage == 1).Select(s => s.RowID)) });

                    foreach (var item in _u.wLst) {
                        if (_u.wLst.Where(q => q.wGuid == item.wGuid).Count() > 1 && !_IOURowIdLst.Contains(item.RowID ?? 0)) {
                            foreach (var groupitem in _u.wLst.Where(q => q.wGuid == item.wGuid).ToList()) {
                                _IOURowIdLst.Add(groupitem.RowID ?? 0);
                            }
                            string _wTransferType = list.Where(x => x.wIsInternal == "N" && x.wPrtPage == 1 && x.RowID == item.RowID).FirstOrDefault().wTransferType;
                            await BaseSinglePrint(item.RowID ?? 0, _wTransferType);
                        }
                    }
                }

                foreach (var item in list.Where(x => x.wIsInternal == "N" && x.wPrtPage == 1)) {
                    if (!_chipRowIdLst.Contains(item.RowID) && !_IOURowIdLst.Contains(item.RowID)) {
                        await BaseSinglePrint(item.RowID, item.wTransferType);
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            } finally {
                if (pClose) {
                    Run_CloseCommand(true);
                }
            }

        }

        public void GenTransferGuid() {
            TransferGuid = string.Concat(DateTime.UtcNow.AddHours(8).ToString("yyyyMMddHHmmssfff"), "_", LoginInfo.wCompMainNo.ToString().PadRight(4, '0'), "_", "STC");
        }

        public void GenTransferGuid(String pTransferType) {
            TransferGuid = string.Concat(DateTime.UtcNow.AddHours(8).ToString("yyyyMMddHHmmssfff"), "_", LoginInfo.wCompMainNo.ToString().PadRight(4, '0'), "_", pTransferType);
        }

        /// <summary>
        ///
        /// </summary>
        /// <param name="pType">3 varchar</param>
        /// <returns></returns>
        public string GenGuid(string pType) {
            return string.Concat(DateTime.UtcNow.AddHours(8).ToString("yyyyMMddHHmmssfff"), "_", LoginInfo.wCompMainNo.ToString().PadRight(4, '0'), "_", pType);
        }

        public long GenRequestID() {
            return long.Parse(string.Concat(DateTime.UtcNow.AddHours(8).ToString("yyMMddHHmmssfff"), LoginInfo.wCompMainNo.ToString().PadRight(4, '0')));
        }

        public bool CheckCRMBar_Special_Right(string pAgentCodeIn) {
            bool _rtn = false;

            _rtn = SysInfo.mLookup.Where(q => q.wType == "CRMBAR_SPECIAL_RIGHT" && q.wCode == pAgentCodeIn).Count() > 0;

            return _rtn;
        }

        public void ExportFromGridControl<T>(GridControl pList, object pItemsSource) where T : class {
            ReportExport<T, List<T>> _s = new ReportExport<T, List<T>>();

            if (pItemsSource == null && pList != null)
                pItemsSource = pList.ItemsSource;

            if (pItemsSource == null || _s.DataToExport == null || _s.DataToExport.Count() == 0) {
                if (pItemsSource is IEnumerable<T>)
                    _s.DataToExport = (pItemsSource as IEnumerable<T>).ToList();
                else if (pItemsSource is List<T>)
                    _s.DataToExport = pItemsSource as List<T>;
                else if (pItemsSource is ListCollectionView && (pItemsSource as ListCollectionView).OfType<T>() != null)
                    _s.DataToExport = (pItemsSource as ListCollectionView).OfType<T>().ToList();
                else if (pItemsSource is ObservableCollection<T>)
                    _s.DataToExport = (pItemsSource as ObservableCollection<T>).ToList();
                else
                    return;
            }

            _s.ShowAll = false;
            Dictionary<string, BindingData> _bindingDataDict;
            _bindingDataDict = new Dictionary<string, BindingData>();
            _s.ListViewHeaderList = new List<string>();

            foreach (GridColumn _vc in pList.Columns) {
                string _bindingFieldName = "";
                IValueConverter _converter = null;
                object _converterParam = null;
                string _header = _vc.Header.ToString();

                Binding _binding = _vc.Binding as Binding;
                if (_binding != null) {
                    _bindingFieldName = _binding.Path.Path.Replace("RowData.Row.", "");
                    _converter = _binding.Converter;
                    _converterParam = _binding.ConverterParameter;
                }

                if (!string.IsNullOrEmpty(_bindingFieldName) && !string.IsNullOrEmpty(_header)) {
                    _s.ListViewHeaderList.Add(_header);
                    _bindingDataDict[_bindingFieldName] = new BindingData() { Header = _header, Converter = _converter, ConverterParam = _converterParam };
                }
            }

            if (_bindingDataDict.Count() > 0) {
                _s.CreateExcelRef();
                _s.GenerateReport(_bindingDataDict);
            } else {
                ShowMessage(DialogType.Information, Lang.global_msgInfoExportColumnsZero);

            }
        }

        #region Credit Summary

        public async Task<GetAgentSummaryCredit_UpLvl_V2Rp> GetAgentSummaryCredit_UpLvl_V2Async(GetAgentSummaryCredit_UpLvl_Dtl_V2Rt _pRt) {
            return await _repository.GetAgentSummaryCredit_UpLvl_V2Async(_pRt);
        }

        public async Task<GetAgentSummaryCredit_UpLvl_V3Rp> GetAgentSummaryCredit_UpLvl_V3Async(GetAgentSummaryCredit_UpLvl_Dtl_V3Rt _pRt) {
            return await _repository.GetAgentSummaryCredit_UpLvl_V3Async(_pRt);
        }

        public GetAgentSummaryCredit_UpLvl_Dtl_V2Rp GetAgentSummaryCredit_UpLvl_Dtl_V2(GetAgentSummaryCredit_UpLvl_Dtl_V2Rt _pRt) {
            return _repository.GetAgentSummaryCredit_UpLvl_Dtl_V2(_pRt);
        }

        public GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldCommRp GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldComm(GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldCommRt _pRt) {
            return _repository.GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldComm(_pRt);
        }

        public GetAgentSummaryCredit_UpLvl_Dtl_V3Rp GetAgentSummaryCredit_UpLvl_Dtl_V3(GetAgentSummaryCredit_UpLvl_Dtl_V3Rt _pRt) {
            return _repository.GetAgentSummaryCredit_UpLvl_Dtl_V3(_pRt);
        }

        public GetAgentSummaryCredit_Dtl_V2Rp GetAgentSummaryCredit_Dtl_V2(GetAgentSummaryCredit_UpLvl_Dtl_V2Rt _pRt) {
            return _repository.GetAgentSummaryCredit_Dtl_V2(_pRt);
        }

        public GetAgentSummaryCredit_Dtl_V3Rp GetAgentSummaryCredit_Dtl_V3(GetAgentSummaryCredit_UpLvl_Dtl_V3Rt _pRt) {
            return _repository.GetAgentSummaryCredit_Dtl_V3(_pRt);
        }

        public GetAgentSummaryCredit_FreezeDtlRp GetAgentSummaryCredit_FreezeDtl(GetAgentSummaryCredit_FreezeDtlRt _pRt) {
            return _repository.GetAgentSummaryCredit_FreezeDtl(_pRt);
        }

        public GetAgentSummaryCredit_IOUPenalty_V2Rp GetAgentSummaryCredit_IOUPenalty_V2(GetAgentSummaryCredit_IOUPenalty_V2Rt _pRt) {
            return _repository.GetAgentSummaryCredit_IOUPenalty_V2(_pRt);
        }

        public async Task<GetHtmlRp> GetHtml(GetHtmlRt pRt) {
            return await _repository.GetHtml(pRt);
        }

        #endregion Credit Summary

        #region IPAD3BO
        public async void PostIPad3Bo(IPAD3BOType pType, Ipad3BoModel pRt) {

            if (!string.IsNullOrEmpty(pRt.pdevice) && (SysInfo.mSysTable.Where(x => x.wItemCode == "IS_IPAD3BO_APP_AUTH" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "") == "Y") {

                if (((SysInfo.mSysTable.Where(x => x.wItemCode == "IPAD3BO_URL_SC_ON_OFF" && x.wCompNo == 0 && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "") == "Y") ||
                    ((SysInfo.mSysTable.Where(x => x.wItemCode == "IPAD3BO_URL_SC_ON_OFF" && x.wCompNo == LoginInfo.wCompNo && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "") == "Y")) {
                    switch (pType) {
                        case IPAD3BOType.Post_Profile:
                            pType = IPAD3BOType.SC_Post_Profile;
                            break;
                        case IPAD3BOType.Post_Rolling:
                            pType = IPAD3BOType.SC_Post_Rolling;
                            break;
                        case IPAD3BOType.Post_CardAction:
                            pType = IPAD3BOType.SC_Post_CardAction;
                            break;
                        case IPAD3BOType.Post_PasswordAction:
                            pType = IPAD3BOType.SC_Post_PasswordAction;
                            break;
                    }
                }

                PostIpad3BORt _rt = new PostIpad3BORt() { pType = pType };
                switch (pType) {
                    case IPAD3BOType.Post_Profile:
                    case IPAD3BOType.SC_Post_Profile:
                        _rt.pPostAgentProfileActionModel = (Ipad3Bo_PostAgentProfileActionModel)pRt;
                        break;
                    case IPAD3BOType.Post_Rolling:
                    case IPAD3BOType.SC_Post_Rolling:
                        _rt.pPostAgentRollingActionModel = (Ipad3Bo_PostAgentRollingActionModel)pRt;
                        break;
                    case IPAD3BOType.Post_CardAction:
                    case IPAD3BOType.SC_Post_CardAction:
                        _rt.pPostAgentCardActionModel = (Ipad3Bo_PostAgentCardActionModel)pRt;
                        break;
                    case IPAD3BOType.Post_PasswordAction:
                    case IPAD3BOType.SC_Post_PasswordAction:
                        _rt.pPostAgentPasswordActionModel = (Ipad3Bo_PostAgentPasswordActionModel)pRt;
                        break;
                }

                OnlyMsgRp_Base _Rtn = await _repository.PostIpad3BoAsync(_rt);

                if (_Rtn.ErrCode != 0) {
                    if (_Rtn.msg != null) {
                        ShowMessage(DialogType.Error, _Rtn.msg);
                    }
                }
            }

        }
        #endregion

        #region SunApp Checking

        public async Task<CheckAgentIVRResultModel> GetAgentMobileStatus(string pAgentCodeIn) {
            CheckAgentIVRResultModel CheckAgentIVRResult = new CheckAgentIVRResultModel();
            var responseString = await _repository.GetAgentMobileStatus("GetMobileStatus", pAgentCodeIn);
            try {
                CheckAgentIVRResult = JsonConvert.DeserializeObject<CheckAgentIVRResultModel>(responseString);
            } catch (Exception) {

            }

            return CheckAgentIVRResult;
        }

        #endregion

        #region BPlay

        public async Task<GetBPlayTranDtl_BaseRp> GetBPlayTranDtl_Base(string pRefNo) {
            GetBPlayTranDtl_BaseRp _rtn = new GetBPlayTranDtl_BaseRp();
            _rtn = await _repository.GetBPlayTranDtl_BaseAsync(new GetBPlayTranDtl_BaseRt() { pBPlayTranRefNo = pRefNo});
      
            return _rtn;
        }

        #endregion

    }
}