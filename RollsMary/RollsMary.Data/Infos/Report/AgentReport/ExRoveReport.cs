using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.OptionLst;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Data.Linq;
using System.IO;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    public class ExRoveReport : BaseExcelReport, IExcelReport {
        public ExRoveReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            long pRowID;
            pRowID = Convert.ToInt64(__valCollect["pRowID"]);
            //pRowID = 10000000023062;
            if (__valCollect["pCompNo"] is string) if (!Int32.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo)) pCompNo = -1;
            long pUpdateUserRid = Convert.ToInt64(__valCollect["pUpdateUserRid"]);

            string _templatePath = __currDirectory + "ExcelTemplate\\" + GetTemplateFileName(pCompNo);

            //pCompNo = 23;

            try {
                ReportInfo rptInfo = new ReportInfo();
                List<GetRoveIdentityResult> RoveIdentityLst = rptInfo.GetRoveIdentity(pRowID, pUpdateUserRid);

                GetRoveTranResult RoveTranLst = rptInfo.GetRoveTran(pRowID);
                GetRoveTranDtlResult RoveTranDtlLst = rptInfo.GetRoveTranDtl(pRowID);
                string _wType = RoveTranLst.wHasThirdParty == 'Y' ? "PLAYER" : "AGENT";


                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                switch (pCompNo) {
                    case 70:
                    case 22:
                    case 60:
                    case 18:
                    case 61:
                        #region 永利
                        //1. Participants
                        _ws.Cells["B1"].Value = pCompNo == 70 ? "Wynn Palace Junkets ROVE Report 永利皇宮賭廳巨額交易報告書" : "Wynn Macau Junkets ROVE Report 永利澳門賭廳巨額交易報告書";
                        _ws.Cells["B5"].Value = "太陽城貴賓會";
                        _ws.Cells["M5"].Value = "E281";
                        _ws.Cells["X5"].Value = RoveTranLst.wReportNo;


                        //2. Identification of Guest
                        GetRoveIdentityResult RoveIdentity = new GetRoveIdentityResult();


                        RoveIdentity = RoveIdentityLst.Where(x => x.wType.Equals(_wType)).FirstOrDefault();
                        _ws.Cells["G8"].Value = RoveIdentity.wCName;
                        _ws.Cells["Z8"].Value = RoveIdentity.wMembershipNo;



                        if (RoveIdentity.wIDType == "ID") {
                            bool isMAC = false;
                            bool isHKG = false;
                            bool isCHN = false;
                            bool isOther = false;
                            switch (RoveIdentity.wIDIssuePlace) {
                                case "MAC":
                                    isMAC = true;
                                    break;
                                case "HKG":
                                    isHKG = true;
                                    break;
                                case "CHN":
                                    isCHN = true;
                                    break;
                                default:
                                    isOther = true;
                                    _ws.Cells["AB9"].Value = RoveIdentity.wOtherIDType;
                                    break;
                            }

                            AddCheckBoxImg(_ws, isMAC, 7, 8, false);
                            AddCheckBoxImg(_ws, isHKG, 11, 8, false);
                            AddCheckBoxImg(_ws, isCHN, 15, 8, false);
                            AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "PASSPORT"), 18, 8, false);
                            AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "PERMIT"), 22, 8, false);
                            AddCheckBoxImg(_ws, isOther, 25, 8, false);

                        } else {

                            AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "MOID"), 7, 8, false);
                            AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "HKID"), 11, 8, false);
                            AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "CNID"), 15, 8, false);
                            AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "PASSPORT"), 18, 8, false);
                            AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "PERMIT"), 22, 8, false);
                            AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "OTHERS"), 25, 8, false);

                        }


                        AddCheckBoxImg(_ws, (RoveIdentity.wGender == 'M'), 22, 9, false);
                        AddCheckBoxImg(_ws, (RoveIdentity.wGender == 'F'), 25, 9, false);

                        _ws.Cells["G10"].Value = RoveIdentity.wIDNo;
                        _ws.Cells["B12"].Value = RoveIdentity.wBirthDate == null ? "" : RoveIdentity.wBirthDate.Value.ToString("dd/MM/yyyy");
                        _ws.Cells["H12"].Value = RoveIdentity.wBirthPlaceCName;
                        _ws.Cells["S12"].Value = RoveIdentity.wNationalityCName;


                        switch (RoveIdentity.wProfessionType) {
                            case "10":
                                _ws.Cells["F17"].Value = RoveIdentity.wOccupation;
                                break;
                            case "20":
                                _ws.Cells["Q17"].Value = RoveIdentity.wOccupation;
                                break;
                            case "30":
                                break;
                            case "40":
                                _ws.Cells["F19"].Value = RoveIdentity.wOccupation;
                                break;
                            case "50":
                                _ws.Cells["Q19"].Value = RoveIdentity.wOccupation;
                                break;
                            case "99":
                                _ws.Cells["AB19"].Value = RoveIdentity.wOtherProfessionType;
                                break;
                        }

                        AddCheckBoxImg(_ws, (RoveIdentity.wProfessionType == "10"), 1, 15, false);
                        AddCheckBoxImg(_ws, (RoveIdentity.wProfessionType == "20"), 12, 15, false);
                        AddCheckBoxImg(_ws, (RoveIdentity.wProfessionType == "30"), 25, 15, false);
                        AddCheckBoxImg(_ws, (RoveIdentity.wProfessionType == "40"), 1, 17, false);
                        AddCheckBoxImg(_ws, (RoveIdentity.wProfessionType == "50"), 12, 17, false);
                        AddCheckBoxImg(_ws, (RoveIdentity.wProfessionType == "99"), 25, 17, false);

                        _ws.Cells["E22"].Value = RoveIdentity.wCountryCName;
                        _ws.Cells["K22"].Value = RoveIdentity.wProvince;
                        _ws.Cells["T22"].Value = RoveIdentity.wCity;
                        _ws.Cells["AC22"].Value = RoveIdentity.wStreet;

                        _ws.Cells["D23"].Value = RoveIdentity.wDoorNo;
                        _ws.Cells["L23"].Value = RoveIdentity.wBuilding;
                        _ws.Cells["U22"].Value = RoveIdentity.wFloor;
                        _ws.Cells["AC23"].Value = RoveIdentity.wFlat;


                        AddCheckBoxImg(_ws, true, 1, 25, false);
                        AddCheckBoxImg(_ws, false, 1, 26, false);
                        AddCheckBoxImg(_ws, false, 1, 27, false);
                        AddCheckBoxImg(_ws, false, 13, 25, false);
                        AddCheckBoxImg(_ws, false, 13, 26, false);
                        AddCheckBoxImg(_ws, false, 13, 27, false);
                        AddCheckBoxImg(_ws, false, 23, 26, false);
                        AddCheckBoxImg(_ws, false, 23, 27, false);


                        //Add Attachment 
                        if (RoveIdentity.wDocRowIdID != null && RoveIdentity.wDoc1.Length > 0) AddAttachment(__excel.Worksheets[1], RoveIdentity.wDoc1);
                        if (RoveIdentity.wDocRowIdPassport != null && RoveIdentity.wDoc2.Length > 0) AddAttachment(__excel.Worksheets[2], RoveIdentity.wDoc2);


                        //3. Transaction Detail

                        _ws.Cells["B32"].Value = RoveTranLst.wDate.ToString("dd/MM/yyyy");

                        string _wTenderType = TenderTypeLst.Options.Where(x => x.Key.Equals(RoveTranDtlLst.wTenderType)).FirstOrDefault().Title;

                        switch (RoveTranDtlLst.wTranType) {
                            case "A":
                                _ws.Cells["O37"].Value = RoveTranDtlLst.wAmountHKD;
                                _ws.Cells["V37"].Value = _wTenderType;
                                break;
                            case "B":
                                _ws.Cells["O38"].Value = RoveTranDtlLst.wAmountHKD;
                                _ws.Cells["V38"].Value = _wTenderType;
                                break;
                            case "D":
                                _ws.Cells["O39"].Value = RoveTranDtlLst.wAmountHKD;
                                _ws.Cells["V39"].Value = _wTenderType;
                                break;
                            case "E":
                                _ws.Cells["O40"].Value = RoveTranDtlLst.wAmountHKD;
                                _ws.Cells["V40"].Value = _wTenderType;
                                break;
                            case "H":
                                _ws.Cells["O41"].Value = RoveTranDtlLst.wAmountHKD;
                                _ws.Cells["V41"].Value = _wTenderType;
                                break;
                            case "K":
                                _ws.Cells["O45"].Value = RoveTranDtlLst.wAmountHKD;
                                _ws.Cells["V45"].Value = _wTenderType;
                                break;
                            case "L":
                                _ws.Cells["O46"].Value = RoveTranDtlLst.wAmountHKD;
                                _ws.Cells["V46"].Value = _wTenderType;
                                break;
                            case "N":
                                _ws.Cells["O47"].Value = RoveTranDtlLst.wAmountHKD;
                                _ws.Cells["V47"].Value = _wTenderType;
                                break;
                            case "O":
                                _ws.Cells["O48"].Value = RoveTranDtlLst.wAmountHKD;
                                _ws.Cells["V48"].Value = _wTenderType;
                                break;
                            case "P":
                                _ws.Cells["O49"].Value = RoveTranDtlLst.wAmountHKD;
                                _ws.Cells["V49"].Value = _wTenderType;
                                break;
                            case "Q":
                                _ws.Cells["O50"].Value = RoveTranDtlLst.wAmountHKD;
                                _ws.Cells["V50"].Value = _wTenderType;
                                break;
                            case "U":
                                _ws.Cells["O51"].Value = RoveTranDtlLst.wAmountHKD;
                                _ws.Cells["V51"].Value = _wTenderType;
                                break;

                        }

                        AddCheckBoxImg(_ws, (RoveTranDtlLst.wTranType == "A"), 1, 36, false);
                        AddCheckBoxImg(_ws, (RoveTranDtlLst.wTranType == "B"), 1, 37, false);
                        AddCheckBoxImg(_ws, (RoveTranDtlLst.wTranType == "D"), 1, 38, false);
                        AddCheckBoxImg(_ws, (RoveTranDtlLst.wTranType == "E"), 1, 39, false);
                        AddCheckBoxImg(_ws, (RoveTranDtlLst.wTranType == "H"), 1, 40, false);
                        AddCheckBoxImg(_ws, (RoveTranDtlLst.wTranType == "K"), 1, 44, false);
                        AddCheckBoxImg(_ws, (RoveTranDtlLst.wTranType == "L"), 1, 45, false);
                        AddCheckBoxImg(_ws, (RoveTranDtlLst.wTranType == "N"), 1, 46, false);
                        AddCheckBoxImg(_ws, (RoveTranDtlLst.wTranType == "O"), 1, 47, false);
                        AddCheckBoxImg(_ws, (RoveTranDtlLst.wTranType == "P"), 1, 48, false);
                        AddCheckBoxImg(_ws, (RoveTranDtlLst.wTranType == "Q"), 1, 49, false);
                        AddCheckBoxImg(_ws, (RoveTranDtlLst.wTranType == "U"), 1, 50, false);


                        //4. Identification of Beneficiary
                        if (RoveTranLst.wHasThirdParty == 'Y') {

                            //_wsChk.Cells["B37"].Value = true;
                            AddCheckBoxImg(_ws, false, 2, 55, true);
                            AddCheckBoxImg(_ws, true, 9, 55, true);

                            AddCheckBoxImg(_ws, true, 1, 58, false);
                            AddCheckBoxImg(_ws, true, 1, 62, false);

                            RoveIdentity = RoveIdentityLst.Where(x => x.wType.Equals("AGENT")).FirstOrDefault();
                            _ws.Cells["G68"].Value = RoveIdentity.wCName;
                            _ws.Cells["Z68"].Value = RoveIdentity.wMembershipNo;

                            //Type of ID
                            if (RoveIdentity.wIDType == "ID") {
                                bool isMAC = false;
                                bool isHKG = false;
                                bool isCHN = false;
                                bool isOther = false;
                                switch (RoveIdentity.wIDIssuePlace) {
                                    case "MAC":
                                        isMAC = true;
                                        break;
                                    case "HKG":
                                        isHKG = true;
                                        break;
                                    case "CHN":
                                        isCHN = true;
                                        break;
                                    default:
                                        isOther = true;
                                        _ws.Cells["AB58"].Value = RoveIdentity.wOtherIDType;
                                        break;
                                }

                                AddCheckBoxImg(_ws, isMAC, 7, 68, false);
                                AddCheckBoxImg(_ws, isHKG, 11, 68, false);
                                AddCheckBoxImg(_ws, isCHN, 15, 68, false);
                                AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "PASSPORT"), 18, 68, false);
                                AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "PERMIT"), 22, 68, false);
                                AddCheckBoxImg(_ws, isOther, 25, 57, false);

                            } else {

                                AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "MOID"), 7, 68, false);
                                AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "HKID"), 11, 68, false);
                                AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "CNID"), 15, 68, false);
                                AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "PASSPORT"), 18, 68, false);
                                AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "PERMIT"), 22, 68, false);
                                AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "OTHERS"), 25, 68, false);

                            }

                            //Gender


                            AddCheckBoxImg(_ws, (RoveIdentity.wGender == 'M'), 22, 58, false);
                            AddCheckBoxImg(_ws, (RoveIdentity.wGender == 'F'), 25, 58, false);

                            _ws.Cells["G70"].Value = RoveIdentity.wIDNo;
                            _ws.Cells["B72"].Value = RoveIdentity.wBirthDate == null ? "" : RoveIdentity.wBirthDate.Value.ToString("dd/MM/yyyy");
                            _ws.Cells["H72"].Value = RoveIdentity.wBirthPlaceCName;
                            _ws.Cells["S72"].Value = RoveIdentity.wNationalityCName;

                            switch (RoveIdentity.wProfessionType) {
                                case "10":
                                    _ws.Cells["F77"].Value = RoveIdentity.wOccupation;
                                    //_wsChk.Cells["B46"].Value = true;
                                    break;
                                case "20":
                                    _ws.Cells["Q77"].Value = RoveIdentity.wOccupation;
                                    //_wsChk.Cells["B47"].Value = true;
                                    break;
                                case "40":
                                    _ws.Cells["F79"].Value = RoveIdentity.wOccupation;
                                    //_wsChk.Cells["B49"].Value = true;
                                    break;
                                case "50":
                                    _ws.Cells["Q79"].Value = RoveIdentity.wOccupation;
                                    //_wsChk.Cells["B50"].Value = true;
                                    break;
                                case "99":
                                    _ws.Cells["Z79"].Value = RoveIdentity.wOtherProfessionType;
                                    //_wsChk.Cells["B51"].Value = true;
                                    break;
                            }

                            AddCheckBoxImg(_ws, (RoveIdentity.wProfessionType == "10"), 1, 75, false);
                            AddCheckBoxImg(_ws, (RoveIdentity.wProfessionType == "20"), 12, 75, false);
                            AddCheckBoxImg(_ws, (RoveIdentity.wProfessionType == "30"), 25, 75, false);
                            AddCheckBoxImg(_ws, (RoveIdentity.wProfessionType == "40"), 1, 77, false);
                            AddCheckBoxImg(_ws, (RoveIdentity.wProfessionType == "50"), 12, 77, false);
                            AddCheckBoxImg(_ws, (RoveIdentity.wProfessionType == "99"), 25, 77, false);


                            //_wsChk.Cells["B52"].Value = true;

                            _ws.Cells["F82"].Value = RoveIdentity.wCountryCName;
                            _ws.Cells["K82"].Value = RoveIdentity.wProvince;
                            _ws.Cells["T82"].Value = RoveIdentity.wCity;
                            _ws.Cells["AD82"].Value = RoveIdentity.wStreet;
                            _ws.Cells["D83"].Value = RoveIdentity.wDoorNo;
                            _ws.Cells["L83"].Value = RoveIdentity.wBuilding;
                            _ws.Cells["U83"].Value = RoveIdentity.wFloor;
                            _ws.Cells["AD83"].Value = RoveIdentity.wFlat;



                        } else {
                            //_wsChk.Cells["B36"].Value = true;
                            AddCheckBoxImg(_ws, true, 2, 55, true);
                            AddCheckBoxImg(_ws, false, 9, 55, true);
                            AddCheckBoxImg(_ws, false, 1, 58, false);
                            AddCheckBoxImg(_ws, false, 1, 62, false);

                            AddCheckBoxImg(_ws, false, 7, 68, false);
                            AddCheckBoxImg(_ws, false, 11, 68, false);
                            AddCheckBoxImg(_ws, false, 15, 68, false);
                            AddCheckBoxImg(_ws, false, 18, 68, false);
                            AddCheckBoxImg(_ws, false, 22, 68, false);
                            AddCheckBoxImg(_ws, false, 25, 68, false);

                            AddCheckBoxImg(_ws, false, 1, 75, false);
                            AddCheckBoxImg(_ws, false, 12, 75, false);
                            AddCheckBoxImg(_ws, false, 25, 75, false);
                            AddCheckBoxImg(_ws, false, 1, 77, false);
                            AddCheckBoxImg(_ws, false, 12, 77, false);
                            AddCheckBoxImg(_ws, false, 25, 77, false);
                        }

                        //Role in Transaction
                        AddCheckBoxImg(_ws, false, 6, 58, false);
                        AddCheckBoxImg(_ws, false, 13, 58, false);
                        AddCheckBoxImg(_ws, false, 22, 58, false);
                        AddCheckBoxImg(_ws, false, 30, 58, false);
                        AddCheckBoxImg(_ws, false, 1, 59, false);
                        AddCheckBoxImg(_ws, false, 13, 59, false);

                        //Description of the Party Disclosed
                        AddCheckBoxImg(_ws, false, 9, 62, false);
                        AddCheckBoxImg(_ws, false, 26, 62, false);
                        AddCheckBoxImg(_ws, false, 1, 63, false);
                        AddCheckBoxImg(_ws, false, 17, 63, false);
                        AddCheckBoxImg(_ws, false, 26, 63, false);
                        AddCheckBoxImg(_ws, false, 1, 64, false);

                        //Attachments: for ID and transaction verification
                        AddCheckBoxImg(_ws, (RoveTranLst.wHasThirdParty == 'Y'), 1, 85, false);
                        AddCheckBoxImg(_ws, false, 1, 86, false);
                        AddCheckBoxImg(_ws, false, 1, 87, false);
                        AddCheckBoxImg(_ws, false, 14, 85, false);
                        AddCheckBoxImg(_ws, false, 14, 86, false);
                        AddCheckBoxImg(_ws, false, 14, 87, false);
                        AddCheckBoxImg(_ws, false, 24, 86, false);
                        AddCheckBoxImg(_ws, false, 24, 87, false);

                        //Add Attachment 
                        if (RoveIdentity.wDocRowIdID != null && RoveIdentity.wDoc1.Length > 0) AddAttachment(__excel.Worksheets[3], RoveIdentity.wDoc1);
                        if (RoveIdentity.wDocRowIdPassport != null && RoveIdentity.wDoc2.Length > 0) AddAttachment(__excel.Worksheets[4], RoveIdentity.wDoc2);

                        switch (RoveTranLst.wSourceOfFund) {
                            case "SAVING":
                                break;
                            case "IOU":
                                break;
                            case "OTHERS":
                                _ws.Cells["U94"].Value = RoveTranLst.wOtherSourceOfFund;
                                break;
                        }

                        AddCheckBoxImg(_ws, (RoveTranLst.wSourceOfFund == "SAVING"), 1, 90, false);
                        AddCheckBoxImg(_ws, false, 1, 91, false);
                        AddCheckBoxImg(_ws, (RoveTranLst.wSourceOfFund == "IOU" && RoveTranLst.wHasThirdParty == 'N'), 1, 92, false);
                        AddCheckBoxImg(_ws, false, 1, 93, false);
                        AddCheckBoxImg(_ws, false, 12, 90, false);
                        AddCheckBoxImg(_ws, (RoveTranLst.wSourceOfFund == "IOU" && RoveTranLst.wHasThirdParty == 'Y'), 12, 91, false);
                        AddCheckBoxImg(_ws, false, 12, 92, false);
                        AddCheckBoxImg(_ws, false, 12, 93, false);
                        AddCheckBoxImg(_ws, (RoveTranLst.wSourceOfFund == "OTHERS"), 1, 94, false);

                        if (RoveTranLst.wSourceOfFund == "IOU" && RoveTranLst.wHasThirdParty == 'Y')
                            _ws.Cells["AC92"].Value = RoveIdentity.wCName;

                        _ws.Cells["B99"].Value = RoveIdentity.wUserCName + " (" + RoveIdentity.wStaffNo + ")";
                        _ws.Cells["U99"].Value = RoveTranLst.wDate.ToString("dd/MM/yyyy");
                        _ws.Cells["AB99"].Value = RoveIdentity.wUserTel;


                        //set font size
                        SetFontSize(_ws, 30);
                        #endregion
                        break;
                    case 50:
                    case 28:
                    case 80:
                        // case 23:
                        #region 金沙
                        //Header
                        _ws.Cells["AU4"].Value = RoveTranLst.wReportNo;
                        _ws.Cells["AU6"].Value = RoveTranLst.wDate.ToString("dd/MM/yyyy");
                        //1.
                        AddCheckBoxImg(_ws, false, 2, 7, false);
                        //2.
                        AddCheckBoxImg(_ws, false, 39, 7, false);
                        AddCheckBoxImg(_ws, (pCompNo == 50), 43, 7, false);
                        AddCheckBoxImg(_ws, false, 49, 7, false);
                        AddCheckBoxImg(_ws, (pCompNo == 28), 53, 7, false);
                        AddCheckBoxImg(_ws, (pCompNo == 80), 39, 9, false);

                        //PART I
                        //3.
                        AddCheckBoxImg(_ws, (RoveTranLst.wHasThirdParty != 'Y'), 11, 15, false);
                        AddCheckBoxImg(_ws, (RoveTranLst.wHasThirdParty == 'Y'), 15, 15, false);

                        //PART IA
                        GetRoveIdentityResult RoveIdentity_Sands = new GetRoveIdentityResult();
                        RoveIdentity_Sands = RoveIdentityLst.Where(x => x.wType.Equals(_wType)).FirstOrDefault();
                        _ws.Cells["L24"].Value = RoveIdentity_Sands.wEFirstName;
                        _ws.Cells["AR24"].Value = RoveIdentity_Sands.wELastName;
                        _ws.Cells["H28"].Value = RoveIdentity_Sands.wCName;
                        _ws.Cells["AQ27"].Value = RoveIdentity_Sands.wMembershipNo;
                        _ws.Cells["I30"].Value = RoveIdentity_Sands.wBirthDate == null ? "" : RoveIdentity_Sands.wBirthDate.Value.ToString("dd/MM/yyyy");
                        _ws.Cells["BC37"].Value = RoveIdentity_Sands.wNationalityCName;
                        _ws.Cells["K40"].Value = RoveIdentity_Sands.wIDNo;
                        _ws.Cells["AB40"].Value = RoveIdentity_Sands.wIDExpiryDate.Value.ToString("dd/MM/yyyy");
                        _ws.Cells["BC40"].Value = RoveIdentity_Sands.wOccupation;

                        var _guestAddress = new string[] { RoveIdentity_Sands.wProvince, RoveIdentity_Sands.wCity, RoveIdentity_Sands.wStreet, RoveIdentity_Sands.wDoorNo, RoveIdentity_Sands.wBuilding, RoveIdentity_Sands.wFloor, RoveIdentity_Sands.wFlat };
                        _ws.Cells["W43"].Value = string.Join(" ", _guestAddress.Where(s => !string.IsNullOrWhiteSpace(s)));

                        //9.
                        AddCheckBoxImg(_ws, (RoveIdentity_Sands.wGender == 'M'), 21, 26, false);
                        AddCheckBoxImg(_ws, (RoveIdentity_Sands.wGender == 'F'), 25, 26, false);
                        //12.
                        AddCheckBoxImg(_ws, (RoveIdentity_Sands.wBirthPlace == "CHN"), 32, 29, false);
                        AddCheckBoxImg(_ws, (RoveIdentity_Sands.wBirthPlace == "MAC"), 36, 29, false);
                        AddCheckBoxImg(_ws, (RoveIdentity_Sands.wBirthPlace == "HKG"), 41, 29, false);
                        AddCheckBoxImg(_ws, (RoveIdentity_Sands.wBirthPlace != "CHN" &&
                                             RoveIdentity_Sands.wBirthPlace != "MAC" &&
                                             RoveIdentity_Sands.wBirthPlace != "HKG"), 47, 29, false);

                        if ((RoveIdentity_Sands.wBirthPlace != "CHN" &&
                            RoveIdentity_Sands.wBirthPlace != "MAC" &&
                            RoveIdentity_Sands.wBirthPlace != "HKG")) _ws.Cells["AW34"].Value = RoveIdentity_Sands.wBirthPlaceCName;

                        //13.
                        if (RoveIdentity_Sands.wIDType == "ID") {
                            bool isMAC = false;
                            bool isHKG = false;
                            bool isCHN = false;
                            bool isOther = false;
                            switch (RoveIdentity_Sands.wIDIssuePlace) {
                                case "MAC":
                                    isMAC = true;
                                    break;
                                case "HKG":
                                    isHKG = true;
                                    break;
                                case "CHN":
                                    isCHN = true;
                                    break;
                                default:
                                    isOther = true;
                                    _ws.Cells["AX34"].Value = RoveIdentity_Sands.wOtherIDType;
                                    break;
                            }

                            AddCheckBoxImg(_ws, isMAC, 19, 32, false);
                            AddCheckBoxImg(_ws, isHKG, 26, 32, false);
                            AddCheckBoxImg(_ws, isCHN, 9, 32, false);
                            AddCheckBoxImg(_ws, (RoveIdentity_Sands.wIDType == "PASSPORT"), 35, 32, false);
                            AddCheckBoxImg(_ws, isOther, 41, 32, false);

                        } else {

                            AddCheckBoxImg(_ws, (RoveIdentity_Sands.wIDType == "MOID"), 19, 32, false);
                            AddCheckBoxImg(_ws, (RoveIdentity_Sands.wIDType == "HKID"), 26, 32, false);
                            AddCheckBoxImg(_ws, (RoveIdentity_Sands.wIDType == "CNID"), 9, 32, false);
                            AddCheckBoxImg(_ws, (RoveIdentity_Sands.wIDType == "PASSPORT"), 35, 32, false);
                            AddCheckBoxImg(_ws, (RoveIdentity_Sands.wIDType == "OTHERS"), 41, 32, false);
                            if (RoveIdentity_Sands.wIDType == "OTHERS") _ws.Cells["AX34"].Value = RoveIdentity_Sands.wOtherIDType;
                        }

                        //14.
                        AddCheckBoxImg(_ws, (RoveIdentity_Sands.wIDIssuePlace == "CHN"), 12, 35, false);
                        AddCheckBoxImg(_ws, (RoveIdentity_Sands.wIDIssuePlace == "MAC"), 17, 35, false);
                        AddCheckBoxImg(_ws, (RoveIdentity_Sands.wIDIssuePlace == "HKG"), 22, 35, false);

                        if (RoveIdentity_Sands.wIDType != "CHN" && RoveIdentity_Sands.wIDType != "MAC" && RoveIdentity_Sands.wIDType != "HKG") {
                            AddCheckBoxImg(_ws, true, 29, 35, false);
                            _ws.Cells["AM37"].Value = RoveIdentity_Sands.wOtherIDType;
                        } else {
                            AddCheckBoxImg(_ws, false, 29, 35, false);
                        }

                        //20.
                        AddCheckBoxImg(_ws, false, 9, 44, false);
                        AddCheckBoxImg(_ws, false, 18, 44, false);
                        AddCheckBoxImg(_ws, (RoveTranLst.wSourceOfFund == "IOU"), 32, 44, false);
                        AddCheckBoxImg(_ws, (RoveTranLst.wSourceOfFund == "SAVING"), 39, 44, false);
                        AddCheckBoxImg(_ws, false, 44, 44, false);
                        AddCheckBoxImg(_ws, (RoveTranLst.wSourceOfFund == "OTHERS"), 52, 44, false);
                        _ws.Cells["BG46"].Value = RoveTranLst.wOtherSourceOfFund;
                        //PART IB
                        AddCheckBoxImg(_ws, RoveTranLst.wHasThirdParty != 'Y', 25, 49, false);
                        AddCheckBoxImg(_ws, RoveTranLst.wHasThirdParty == 'Y', 29, 49, false);
                        AddCheckBoxImg(_ws, false, 33, 49, false);
                        AddCheckBoxImg(_ws, false, 37, 49, false);
                        AddCheckBoxImg(_ws, false, 41, 49, false);

                        AddCheckBoxImg(_ws, false, 25, 51, false);
                        AddCheckBoxImg(_ws, false, 29, 51, false);
                        AddCheckBoxImg(_ws, false, 33, 51, false);
                        AddCheckBoxImg(_ws, false, 37, 51, false);
                        AddCheckBoxImg(_ws, false, 41, 51, false);

                        if (RoveTranLst.wHasThirdParty == 'Y') {
                            _ws.Cells["S66"].Value = "A / C by which rolling is compiled";
                            RoveIdentity_Sands = RoveIdentityLst.Where(x => x.wType.Equals("AGENT")).FirstOrDefault();
                            _ws.Cells["L68"].Value = RoveIdentity_Sands.wEFirstName;
                            _ws.Cells["AQ68"].Value = RoveIdentity_Sands.wELastName;
                            _ws.Cells["H72"].Value = RoveIdentity_Sands.wCName;

                            _ws.Cells["I74"].Value = RoveIdentity_Sands.wBirthDate == null ? "" : RoveIdentity_Sands.wBirthDate.Value.ToString("dd/MM/yyyy");
                            _ws.Cells["BC81"].Value = RoveIdentity_Sands.wNationalityCName;
                            _ws.Cells["K84"].Value = RoveIdentity_Sands.wIDNo;
                            _ws.Cells["AB84"].Value = RoveIdentity_Sands.wIDExpiryDate.Value.ToString("dd/MM/yyyy");
                            _ws.Cells["BC84"].Value = RoveIdentity_Sands.wOccupation;
                            _guestAddress = new string[] { RoveIdentity_Sands.wProvince, RoveIdentity_Sands.wCity, RoveIdentity_Sands.wStreet, RoveIdentity_Sands.wDoorNo, RoveIdentity_Sands.wBuilding, RoveIdentity_Sands.wFloor, RoveIdentity_Sands.wFlat };
                            _ws.Cells["W87"].Value = string.Join(" ", _guestAddress.Where(s => !string.IsNullOrWhiteSpace(s)));
                            //a)
                            AddCheckBoxImg(_ws, true, 1, 57, false);
                            AddCheckBoxImg(_ws, false, 8, 57, false);
                            AddCheckBoxImg(_ws, false, 16, 57, false);
                            AddCheckBoxImg(_ws, false, 24, 57, false);
                            AddCheckBoxImg(_ws, false, 43, 57, false);
                            AddCheckBoxImg(_ws, false, 50, 57, false);
                            AddCheckBoxImg(_ws, false, 1, 61, false);
                            //f)
                            AddCheckBoxImg(_ws, (RoveIdentity_Sands.wGender == 'M'), 21, 70, false);
                            AddCheckBoxImg(_ws, (RoveIdentity_Sands.wGender == 'F'), 25, 70, false);

                            //i)
                            AddCheckBoxImg(_ws, (RoveIdentity_Sands.wBirthPlace == "CHN"), 32, 73, false);
                            AddCheckBoxImg(_ws, (RoveIdentity_Sands.wBirthPlace == "MAC"), 36, 73, false);
                            AddCheckBoxImg(_ws, (RoveIdentity_Sands.wBirthPlace == "HKG"), 41, 73, false);
                            AddCheckBoxImg(_ws, (RoveIdentity_Sands.wBirthPlace != "CHN" &&
                                                 RoveIdentity_Sands.wBirthPlace != "MAC" &&
                                                 RoveIdentity_Sands.wBirthPlace != "HKG"), 47, 73, false);

                            if ((RoveIdentity_Sands.wBirthPlace != "CHN" &&
                                RoveIdentity_Sands.wBirthPlace != "MAC" &&
                                RoveIdentity_Sands.wBirthPlace != "HKG")) _ws.Cells["AW78"].Value = RoveIdentity_Sands.wBirthPlaceCName;
                            //j)
                            if (RoveIdentity_Sands.wIDType == "ID") {
                                bool isMAC = false;
                                bool isHKG = false;
                                bool isCHN = false;
                                bool isOther = false;
                                switch (RoveIdentity_Sands.wIDIssuePlace) {
                                    case "MAC":
                                        isMAC = true;
                                        break;
                                    case "HKG":
                                        isHKG = true;
                                        break;
                                    case "CHN":
                                        isCHN = true;
                                        break;
                                    default:
                                        isOther = true;
                                        _ws.Cells["AX78"].Value = RoveIdentity_Sands.wOtherIDType;
                                        break;
                                }

                                AddCheckBoxImg(_ws, isMAC, 19, 76, false);
                                AddCheckBoxImg(_ws, isHKG, 26, 76, false);
                                AddCheckBoxImg(_ws, isCHN, 9, 76, false);
                                AddCheckBoxImg(_ws, (RoveIdentity_Sands.wIDType == "PASSPORT"), 35, 76, false);
                                AddCheckBoxImg(_ws, isOther, 41, 76, false);

                            } else {

                                AddCheckBoxImg(_ws, (RoveIdentity_Sands.wIDType == "MOID"), 19, 76, false);
                                AddCheckBoxImg(_ws, (RoveIdentity_Sands.wIDType == "HKID"), 26, 76, false);
                                AddCheckBoxImg(_ws, (RoveIdentity_Sands.wIDType == "CNID"), 9, 76, false);
                                AddCheckBoxImg(_ws, (RoveIdentity_Sands.wIDType == "PASSPORT"), 35, 76, false);
                                AddCheckBoxImg(_ws, (RoveIdentity_Sands.wIDType == "OTHERS"), 41, 76, false);
                                if (RoveIdentity_Sands.wIDType == "OTHERS") _ws.Cells["AX78"].Value = RoveIdentity_Sands.wOtherIDType;
                            }
                            //k)
                            AddCheckBoxImg(_ws, (RoveIdentity_Sands.wIDIssuePlace == "CHN"), 14, 79, false);
                            AddCheckBoxImg(_ws, (RoveIdentity_Sands.wIDIssuePlace == "MAC"), 19, 79, false);
                            AddCheckBoxImg(_ws, (RoveIdentity_Sands.wIDIssuePlace == "HKG"), 24, 79, false);

                            if (RoveIdentity_Sands.wIDType != "CHN" && RoveIdentity_Sands.wIDType != "MAC" && RoveIdentity_Sands.wIDType != "HKG") {
                                AddCheckBoxImg(_ws, true, 31, 79, false);
                                _ws.Cells["AM80"].Value = RoveIdentity_Sands.wOtherIDType;
                            } else {
                                AddCheckBoxImg(_ws, false, 31, 79, false);
                            }



                        } else {
                            //a)
                            AddCheckBoxImg(_ws, false, 1, 57, false);
                            AddCheckBoxImg(_ws, false, 8, 57, false);
                            AddCheckBoxImg(_ws, false, 16, 57, false);
                            AddCheckBoxImg(_ws, false, 24, 57, false);
                            AddCheckBoxImg(_ws, false, 43, 57, false);
                            AddCheckBoxImg(_ws, false, 50, 57, false);
                            AddCheckBoxImg(_ws, false, 1, 61, false);
                            //f)
                            AddCheckBoxImg(_ws, false, 21, 70, false);
                            AddCheckBoxImg(_ws, false, 25, 70, false);

                            //i)
                            AddCheckBoxImg(_ws, false, 32, 73, false);
                            AddCheckBoxImg(_ws, false, 36, 73, false);
                            AddCheckBoxImg(_ws, false, 41, 73, false);
                            AddCheckBoxImg(_ws, false, 47, 73, false);

                            //j)
                            AddCheckBoxImg(_ws, false, 19, 76, false);
                            AddCheckBoxImg(_ws, false, 26, 76, false);
                            AddCheckBoxImg(_ws, false, 9, 76, false);
                            AddCheckBoxImg(_ws, false, 35, 76, false);
                            AddCheckBoxImg(_ws, false, 41, 76, false);

                            //k)
                            AddCheckBoxImg(_ws, false, 12, 79, false);
                            AddCheckBoxImg(_ws, false, 17, 79, false);
                            AddCheckBoxImg(_ws, false, 22, 79, false);
                            AddCheckBoxImg(_ws, false, 29, 79, false);
                        }

                        #region PART II
                        string _AmountCell = "Y98";
                        string _TotalAmountCell = "Y126";
                        bool isQutFlow = false;

                        //21.
                        AddCheckBoxImg(_ws, false, 25, 90, false);
                        AddCheckBoxImg(_ws, false, 29, 90, false);

                        //22.
                        AddCheckBoxImg(_ws, (RoveTranDtlLst.wXBR == 'N'), 25, 93, false);
                        AddCheckBoxImg(_ws, (RoveTranDtlLst.wXBR == 'Y'), 29, 93, false);

                        #region 23,24
                        switch (RoveTranDtlLst.wTranType) {
                            case "A":
                                _AmountCell = "Y98";
                                break;
                            case "B":
                                _AmountCell = "Y100";
                                break;
                            case "C":
                                _AmountCell = "Y102";
                                break;
                            case "D":
                                _AmountCell = "Y105";
                                break;
                            case "E":
                                _AmountCell = "Y107";
                                break;
                            case "F":
                                _AmountCell = "Y111";
                                break;
                            case "G":
                                _AmountCell = "Y113";
                                break;
                            case "H":
                                _AmountCell = "Y115";
                                break;

                            case "K":
                                _AmountCell = "BE98";
                                isQutFlow = true;
                                break;
                            case "L":
                                _AmountCell = "BE100";
                                isQutFlow = true;
                                break;
                            case "M":
                                _AmountCell = "BE102";
                                isQutFlow = true;
                                break;

                            case "N":
                                _AmountCell = "BE107";
                                isQutFlow = true;
                                break;
                            case "O":
                                _AmountCell = "BE108";
                                isQutFlow = true;
                                break;
                            case "P":
                                _AmountCell = "BE110";
                                isQutFlow = true;
                                break;
                            case "Q":
                                _AmountCell = "BE114";
                                isQutFlow = true;
                                break;
                            case "R":
                                _AmountCell = "BE116";
                                isQutFlow = true;
                                break;
                            case "S":
                                _AmountCell = "BE118";
                                isQutFlow = true;
                                break;
                            case "T":
                                _AmountCell = "BE120";
                                isQutFlow = true;
                                break;
                            case "U":
                                _AmountCell = "BE122";
                                isQutFlow = true;
                                break;

                        }
                        _TotalAmountCell = isQutFlow ? "BE126" : _TotalAmountCell;
                        _ws.Cells[_AmountCell].Value = RoveTranDtlLst.wAmountHKD;
                        _ws.Cells[_TotalAmountCell].Value = RoveTranDtlLst.wAmountHKD;
                        #endregion

                        #endregion
                        //25
                        AddCheckBoxImg(_ws, (RoveTranDtlLst.wTenderType == "Cash"), 2, 130, false);
                        AddCheckBoxImg(_ws, (RoveTranDtlLst.wTenderType == "NNC"), 25, 132, false);

                        AddCheckBoxImg(_ws, false, 2, 132, false);
                        AddCheckBoxImg(_ws, false, 2, 134, false);
                        AddCheckBoxImg(_ws, false, 2, 136, false);
                        AddCheckBoxImg(_ws, false, 2, 143, false);
                        AddCheckBoxImg(_ws, false, 2, 145, false);
                        AddCheckBoxImg(_ws, false, 2, 147, false);
                        AddCheckBoxImg(_ws, false, 2, 149, false);
                        AddCheckBoxImg(_ws, false, 2, 151, false);
                        AddCheckBoxImg(_ws, false, 2, 153, false);
                        AddCheckBoxImg(_ws, false, 2, 155, false);
                        AddCheckBoxImg(_ws, false, 2, 157, false);
                        AddCheckBoxImg(_ws, false, 2, 159, false);
                        AddCheckBoxImg(_ws, false, 2, 161, false);

                        AddCheckBoxImg(_ws, false, 33, 130, false);
                        AddCheckBoxImg(_ws, false, 46, 132, false);
                        AddCheckBoxImg(_ws, false, 34, 143, false);
                        AddCheckBoxImg(_ws, false, 34, 145, false);
                        AddCheckBoxImg(_ws, false, 34, 149, false);
                        AddCheckBoxImg(_ws, false, 34, 151, false);
                        AddCheckBoxImg(_ws, false, 34, 153, false);



                        #region PART III
                        AddCheckBoxImg(_ws, true, 1, 172, false);
                        AddCheckBoxImg(_ws, (RoveTranLst.wHasThirdParty == 'Y'), 1, 176, false);
                        AddCheckBoxImg(_ws, true, 1, 181, false);

                        AddCheckBoxImg(_ws, false, 1, 186, false);
                        AddCheckBoxImg(_ws, false, 1, 190, false);
                        AddCheckBoxImg(_ws, false, 1, 194, false);

                        AddCheckBoxImg(_ws, false, 23, 176, false);
                        AddCheckBoxImg(_ws, (RoveTranDtlLst.wTranType == "D"), 23, 181, false);
                        AddCheckBoxImg(_ws, (RoveTranDtlLst.wTranType == "N"), 23, 186, false);
                        AddCheckBoxImg(_ws, false, 23, 190, false);
                        AddCheckBoxImg(_ws, false, 23, 194, false);

                        AddCheckBoxImg(_ws, false, 44, 176, false);
                        AddCheckBoxImg(_ws, false, 44, 181, false);
                        AddCheckBoxImg(_ws, false, 44, 186, false);
                        AddCheckBoxImg(_ws, (RoveTranDtlLst.wTranType == "P" || RoveTranDtlLst.wTranType == "E"), 44, 190, false);
                        AddCheckBoxImg(_ws, false, 44, 194, false);

                        #endregion

                        //PART IV
                        _ws.Cells["O201"].Value = RoveIdentity_Sands.wUserCName;
                        _ws.Cells["O204"].Value = RoveIdentity_Sands.wStaffNo;

                        SetFontSize(_ws, 15);

                        #endregion
                        break;

                }



                var printOptions = _ws.PrintOptions;
                printOptions.HorizontalCentered = true;
                printOptions.LeftMargin = 0;
                printOptions.RightMargin = 0;
                printOptions.TopMargin = 0;
                printOptions.BottomMargin = 0;
                printOptions.PaperType = PaperType.A4;

                return ExportPDF(__excel);

            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }


            return __streamArr;
        }

        private void SetFontSize(ExcelWorksheet pWs, int pSize) {
            List<string> Checkmr = new List<string>();

            foreach (var cell in pWs.GetUsedCellRange(true)) {
                if (cell.MergedRange != null) {
                    if (!Checkmr.Contains(cell.MergedRange.ToString())) {
                        Checkmr.Add(cell.MergedRange.ToString());
                        cell.Style.Font.Size = cell.Style.Font.Size - pSize;
                    }
                } else {
                    cell.Style.Font.Size = cell.Style.Font.Size - pSize;
                }

            }

        }

        private string GetTemplateFileName(int pCompNo) {
            string FileName = "";
            switch (pCompNo) {
                case 70:
                case 22:
                case 60:
                case 18:
                case 61:
                    FileName = "RptRoveReport_Wynn.xlsx";
                    break;
                case 28:
                case 50:
                case 80:
                    //case 23:
                    FileName = "RptRoveReport_Sands.xlsx";
                    break;
            }

            return FileName;
        }
        private void AddCheckBoxImg(ExcelWorksheet pWS, bool isChecked, int col, int row, bool isGrey) {

            string _CheckBoxIMG = isGrey ? "Image\\RptRove_CheckBox_Grey.png" : "Image\\RptRove_CheckBox.png";
            string _CheckBoxCheckedIMG = isGrey ? "Image\\RptRove_CheckBox_Checked_Grey.png" : "Image\\RptRove_CheckBox_Checked.png";


            switch (pCompNo) {
                case 70:
                case 22:
                case 60:
                case 18:
                case 61:
                    pWS.Pictures.Add(Path.Combine(__currDirectory, isChecked ? _CheckBoxCheckedIMG : _CheckBoxIMG), PositioningMode.Move, new AnchorCell(pWS.Columns[col], pWS.Rows[row], 4000, 45000));
                    break;
                case 28:
                case 50:
                case 80:
                    //case 23:
                    pWS.Pictures.Add(Path.Combine(__currDirectory, isChecked ? _CheckBoxCheckedIMG : _CheckBoxIMG), PositioningMode.Move, new AnchorCell(pWS.Columns[col], pWS.Rows[row], 3000, 30000), 8, 8);
                    break;
            }

        }

        private void AddAttachment(ExcelWorksheet pWS, Binary pAttachment) {
            MemoryStream _Attachment = new MemoryStream(pAttachment.ToArray());
            pWS.Pictures.Add(_Attachment, PositioningMode.MoveAndSize,
                new AnchorCell(pWS.Columns["C"], pWS.Rows[12], 0, 0),// 100, 80,
                ExcelPictureFormat.Jpeg);
        }
    }
}
