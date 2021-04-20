using System.Collections.Generic;
using RollsMary.Queue.DataContext;
using System.DirectoryServices;
using System;
using RollsMary.Share.Models;
using System.Linq;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public string LDAP_URL;

        public string LDAP_USERNAME;

        public string LDAP_PASSWORD;


        public void ProcessLDAP_ADCheck(ref int? pErrCode, ref string pErrMsg) {
            string pMsg = "";
            LDAP_URL = __info.GetSysTableValue_ByItemCode("LDAP_IP");
            LDAP_USERNAME = __info.GetSysTableValue_ByItemCode("LDAP_USER");
            LDAP_PASSWORD = __info.GetSysTableValue_ByItemCode("LDAP_PW");
            List<GetUsr_QueueResult> UsrLst = __info.GetUsr_Queue("ACTIVE");
            List<GetUsr_QueueResult> CheckUseLst = new List<GetUsr_QueueResult>();
            List<GetUsr_QueueResult> TermUsrLst = new List<GetUsr_QueueResult>();
            List<LdapUserModel> LdapUserLst = new List<LdapUserModel>();
            int _term = 2;
            int result;
            int countLoopUsr = 0;
            int totalLoopUsr = 0;
            foreach (GetUsr_QueueResult LoopUsr in UsrLst) {
                CheckUseLst.Add(LoopUsr);
                countLoopUsr++;
                if (countLoopUsr >= 500 || totalLoopUsr == UsrLst.Count()) {
                    LdapUserLst = GetUserBySamAccountName(CheckUseLst, null, "Rollsmary", ref pMsg);
                    if (pMsg == "") {
                        if (LdapUserLst != null) {
                            foreach (GetUsr_QueueResult Usr in CheckUseLst) {
                                LdapUserModel ldapUser = LdapUserLst.Where(s => (s.wSamAccountName).ToLower() == (Usr.wADAccount).ToLower()).FirstOrDefault();
                                if (ldapUser != null) {
                                    result = ldapUser.wUserAccountControl & _term;
                                    if (result == 2) {
                                        Usr.wStatus = "SUSPEND";
                                        TermUsrLst.Add(Usr);
                                    }
                                } else {
                                    Usr.wStatus = "SUSPEND";
                                    TermUsrLst.Add(Usr);
                                }
                            }
                        }
                    } else {
                        pErrMsg += pMsg;
                    }
                    CheckUseLst = new List<GetUsr_QueueResult>();
                    countLoopUsr = 0;
                }
            }
            if (TermUsrLst.Count > 0) {
                __info.SetUsr(TermUsrLst, ref pErrCode, ref pErrMsg);
                __info.SetUsrDisableMail(TermUsrLst, ref pErrCode, ref pMsg);
            }
        }

        public void ProcessLimoLDAP_ADCheck(ref int? pErrCode, ref string pErrMsg) {
            string pMsg = "";
            LDAP_URL = __info.GetSysTableValue_ByItemCode("LDAP_IP");
            LDAP_USERNAME = __info.GetSysTableValue_ByItemCode("LDAP_USER");
            LDAP_PASSWORD = __info.GetSysTableValue_ByItemCode("LDAP_PW");
            List<GetLimoUser_QueueResult> UsrLst = __info.GetLimoUser_Queue("ACTIVE");
            List<GetLimoUser_QueueResult> CheckUseLst = new List<GetLimoUser_QueueResult>();
            List<GetLimoUser_QueueResult> TermUsrLst = new List<GetLimoUser_QueueResult>();
            List<LdapUserModel> LdapUserLst = new List<LdapUserModel>();
            int _term = 2;
            int result;
            int countLoopUsr = 0;
            int totalLoopUsr = 0;
            foreach (GetLimoUser_QueueResult LoopUsr in UsrLst) {
                CheckUseLst.Add(LoopUsr);
                countLoopUsr++;
                if (countLoopUsr >= 500 || totalLoopUsr == UsrLst.Count()) {
                    LdapUserLst = GetUserBySamAccountName(null, CheckUseLst, "Limo", ref pMsg);
                    if (pMsg == "") {
                        if (LdapUserLst != null) {
                            foreach (GetLimoUser_QueueResult Usr in CheckUseLst) {
                                LdapUserModel ldapUser = LdapUserLst.Where(s => (s.wSamAccountName).ToLower() == (Usr.adAccount).ToLower()).FirstOrDefault();
                                if (ldapUser != null) {
                                    result = ldapUser.wUserAccountControl & _term;
                                    if (result == 2) {
                                        Usr.status = "SUSPEND";
                                        TermUsrLst.Add(Usr);
                                    }
                                } else {
                                    Usr.status = "SUSPEND";
                                    TermUsrLst.Add(Usr);
                                }
                            }
                        }
                    } else {
                        pErrMsg += pMsg;
                    }
                    CheckUseLst = new List<GetLimoUser_QueueResult>();
                    countLoopUsr = 0;
                }
            }
            if (TermUsrLst.Count > 0) {
                __info.UpdateLimoUsr(TermUsrLst, ref pErrCode, ref pErrMsg);
            }
        }

        public List<LdapUserModel> GetUserBySamAccountName(List<GetUsr_QueueResult> pUsrLst, List<GetLimoUser_QueueResult> pLimoUsrLst, string DBName, ref string pMsg) {
            string filter = "";
            pMsg = "";
            string wADAccount = "";

            if (DBName == "Rollsmary") {
                foreach (GetUsr_QueueResult Usr in pUsrLst) {
                    wADAccount = Usr.wADAccount;
                    filter += "(samAccountName=" + escapeSearch(wADAccount) + ")";
                }
            } else if (DBName == "Limo") {
                foreach (GetLimoUser_QueueResult LimoUsr in pLimoUsrLst) {
                    wADAccount = LimoUsr.adAccount;
                    filter += "(samAccountName=" + escapeSearch(wADAccount) + ")";
                }
            }

            List<LdapUserModel> ldapUserList = new List<LdapUserModel>();

            DirectoryEntry rootDirectoryEntry = new DirectoryEntry("LDAP://" + LDAP_URL, LDAP_USERNAME, LDAP_PASSWORD);
            DirectorySearcher directorySearcher = new DirectorySearcher(rootDirectoryEntry);
            directorySearcher.Filter = "(&(objectClass=user)(|" + filter + "))";

            try {
                SearchResultCollection resultCollection = directorySearcher.FindAll();

                if (resultCollection != null) {

                    foreach (SearchResult result in resultCollection) {
                        LdapUserModel ldapUser = new LdapUserModel();

                        //department
                        if (result.Properties["department"].Count > 0) {
                            ldapUser.wDepartment = result.Properties["department"][0].ToString();
                        }

                        //chinese surname
                        if (result.Properties["sn"].Count > 0) {
                            ldapUser.wCSurname = result.Properties["sn"][0].ToString();
                        }

                        //chinese firstname
                        if (result.Properties["givenName"].Count > 0) {
                            ldapUser.wCFirstname = result.Properties["givenName"][0].ToString();
                        }
                        ldapUser.wCFullname = ldapUser.wCSurname + ldapUser.wCFirstname;

                        //employee id
                        if (result.Properties["employeeID"].Count > 0) {
                            ldapUser.wEmployeeID = result.Properties["employeeID"][0].ToString();
                        }

                        //english fullname
                        if (result.Properties["name"].Count > 0) {
                            ldapUser.wEFullname = result.Properties["name"][0].ToString();
                        }

                        //title, position
                        if (result.Properties["title"].Count > 0) {
                            ldapUser.wPosition = result.Properties["title"][0].ToString();
                        }

                        if (result.Properties["samAccountName"].Count > 0) {
                            ldapUser.wSamAccountName = result.Properties["samAccountName"][0].ToString();
                        }

                        if (result.Properties["objectGuid"].Count > 0) {
                            Guid guid = new Guid((byte[])result.Properties["objectGuid"][0]);
                            ldapUser.wGuid = guid.ToString();
                        }

                        if (result.Properties["userAccountControl"].Count > 0) {
                            ldapUser.wUserAccountControl = (int)result.Properties["userAccountControl"][0];
                        }


                        //ldapUser.wDepartment = getDepartmentFromSpecialEmployeeId(ldapUser.wDepartment, ldapUser.wEmployeeID);
                        ldapUserList.Add(ldapUser);
                    }


                }
            } catch (Exception e) {
                pMsg = e.Message;
            }

            return ldapUserList;
        }

        private static string escapeSearch(string src) {
            src = src.Replace(@"*", @"\2a");
            src = src.Replace(@"(", @"\28");
            src = src.Replace(@")", @"\29");
            src = src.Replace(@"\", @"\5c");
            src = src.Replace(@"\0", @"\00");
            src = src.Replace(@"/", @"\2f");
            return src;
        }
    }
}
