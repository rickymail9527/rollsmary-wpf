using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;

namespace RollsMary.Share.Global {

    public static class Variable {

        #region Variable 
        public enum Type {
            TypeKeyIsBusy,
            TypeKeyIsTaskInProgress
        }

        public static event EventHandler<PropertyChangedEventArgs> StaticPropertyChanged = delegate { };

        public static void OnGlobalPropertyChanged(string propertyName) {
            StaticPropertyChanged(
                null,
                new PropertyChangedEventArgs(propertyName));
        }
        #endregion Variable


        #region LogID
        public static bool bIsTracing = false;
        public static string TraceID;
        public static string TraceRemark;

        #endregion

        #region Task
        public enum TaskType {
            NORMAL,
            REPORT_PDF,
            REPORT_EXCEL
        }

        public const int MAX_NUMBER_OF_TASK_TOTAL = 100;
        public const int MAX_NUMBER_OF_TASK_SMS = 10;
        public const int MAX_NUMBER_OF_TASK_REPORT = 10;

        private static Dictionary<string, List<TypeKeyTaskModel>> __typeKeyIsTaskInProgressDict = new Dictionary<string, List<TypeKeyTaskModel>>();
        public static Dictionary<string, List<TypeKeyTaskModel>> TypeKeyIsTaskInProgressDict {
            get { return __typeKeyIsTaskInProgressDict; }
        }

        private static Dictionary<string, int> __taskKeyCountDict = new Dictionary<string, int>();
        public static string Get_IncrementTaskKey(string pTaskKey) {
            if (__taskKeyCountDict.ContainsKey(pTaskKey))
                __taskKeyCountDict[pTaskKey]++;
            else
                __taskKeyCountDict.Add(pTaskKey, 1);

            return pTaskKey + "_" + __taskKeyCountDict[pTaskKey].ToString();
        }

        public static List<TypeKeyTaskModel> TypeKeyTaskLst = new List<TypeKeyTaskModel>();
        private static bool __isInTaskInProgressThreadStarted = false;

        public static void SetTaskInProgress(TypeKeyTaskModel pTypeKeyTask) {
            pTypeKeyTask.TaskKey = pTypeKeyTask.TaskKey ?? "";

            TypeKeyTaskLst.Add(pTypeKeyTask);
            if (!__isInTaskInProgressThreadStarted) {
                StartTaskInProgressThread();
            }
        }

        public static void StartTaskInProgressThread() {
            __isInTaskInProgressThreadStarted = true;
            try {
                while (TypeKeyTaskLst.Any()) {
                    Task.Delay(200);

                    TypeKeyTaskModel pTypeKeyTask = TypeKeyTaskLst.FirstOrDefault();
                    TypeKeyTaskLst.RemoveAt(0);

                    if (TypeKeyIsTaskInProgressDict.ContainsKey(pTypeKeyTask.TypeKey) && TypeKeyIsTaskInProgressDict[pTypeKeyTask.TypeKey].Where(w => w.TaskKey == pTypeKeyTask.TaskKey).Count() == 1 && !pTypeKeyTask.IsInProgress && pTypeKeyTask.RemoveAfterFinished) {
                        //Remove after finished
                        TypeKeyIsTaskInProgressDict[pTypeKeyTask.TypeKey].RemoveAt(TypeKeyIsTaskInProgressDict[pTypeKeyTask.TypeKey].IndexOf(TypeKeyIsTaskInProgressDict[pTypeKeyTask.TypeKey].Where(w => w.TaskKey == pTypeKeyTask.TaskKey).FirstOrDefault()));
                        if (TypeKeyIsTaskInProgressDict[pTypeKeyTask.TypeKey].Count() == 0) {
                            TypeKeyIsTaskInProgressDict.Remove(pTypeKeyTask.TypeKey);
                        }
                    } else {
                        if (TypeKeyIsTaskInProgressDict.ContainsKey(pTypeKeyTask.TypeKey)
                            && TypeKeyIsTaskInProgressDict[pTypeKeyTask.TypeKey].Where(w => w.TaskKey == pTypeKeyTask.TaskKey).Any()) {
                            //Change Type Key task data
                            TypeKeyTaskModel _tkt = TypeKeyIsTaskInProgressDict[pTypeKeyTask.TypeKey].Where(w => w.TaskKey == pTypeKeyTask.TaskKey).FirstOrDefault();
                            _tkt.IsInProgress = pTypeKeyTask.IsInProgress;
                            _tkt.TaskName = pTypeKeyTask.TaskName;
                            _tkt.IsTargetPopup = pTypeKeyTask.IsTargetPopup;
                            _tkt.LastUpdateDateTime = DateTime.Now;
                            _tkt.OriPageLibraryName = pTypeKeyTask.OriPageLibraryName;
                            _tkt.OriPageNamespace = pTypeKeyTask.OriPageNamespace;
                            _tkt.TargetPageLibraryName = pTypeKeyTask.TargetPageLibraryName;
                            _tkt.TargetPageNamespace = pTypeKeyTask.TargetPageNamespace;
                            _tkt.TargetPageParam = pTypeKeyTask.TargetPageParam;
                        } else if (TypeKeyIsTaskInProgressDict.ContainsKey(pTypeKeyTask.TypeKey)
                              && !TypeKeyIsTaskInProgressDict[pTypeKeyTask.TypeKey].Where(w => w.TaskKey == pTypeKeyTask.TaskKey).Any()) {
                            //Add Type Key task data
                            TypeKeyIsTaskInProgressDict[pTypeKeyTask.TypeKey].Add(pTypeKeyTask);

                            CheckMaxCount();
                        } else if (!TypeKeyIsTaskInProgressDict.ContainsKey(pTypeKeyTask.TypeKey)) {
                            //Add TypeKey task data list
                            List<TypeKeyTaskModel> _lst = new List<TypeKeyTaskModel>();
                            _lst.Add(pTypeKeyTask);
                            TypeKeyIsTaskInProgressDict.Add(pTypeKeyTask.TypeKey, _lst);

                            CheckMaxCount();
                        }
                    }

                    OnGlobalPropertyChanged(Variable.Type.TypeKeyIsTaskInProgress.ToString());
                }
            } catch (Exception) {
            } finally {
                __isInTaskInProgressThreadStarted = false;
            }
        }

        private static void CheckMaxCount() {

            //Check Excel Count
            if (TypeKeyIsTaskInProgressDict.ContainsKey("Excel") && TypeKeyIsTaskInProgressDict["Excel"].Where(w => w.TaskKey.Split('_')[0] == "Report").Count() > MAX_NUMBER_OF_TASK_REPORT) {
                TypeKeyIsTaskInProgressDict["Excel"].RemoveAt(TypeKeyIsTaskInProgressDict["Excel"].IndexOf(TypeKeyIsTaskInProgressDict["Excel"].Where(w => w.TaskKey.Split('_')[0] == "Report").OrderBy(ob => ob.LastUpdateDateTime).FirstOrDefault()));
            }

            //Check Pdf Count
            if (TypeKeyIsTaskInProgressDict.ContainsKey("Pdf") && TypeKeyIsTaskInProgressDict["Pdf"].Where(w => w.TaskKey.Split('_')[0] == "Report").Count() > MAX_NUMBER_OF_TASK_REPORT) {
                TypeKeyIsTaskInProgressDict["Pdf"].RemoveAt(TypeKeyIsTaskInProgressDict["Pdf"].IndexOf(TypeKeyIsTaskInProgressDict["Pdf"].Where(w => w.TaskKey.Split('_')[0] == "Report").OrderBy(ob => ob.LastUpdateDateTime).FirstOrDefault()));
            }

            //Check SMS Count
            if (TypeKeyIsTaskInProgressDict.ContainsKey("SMS") && TypeKeyIsTaskInProgressDict["SMS"].Where(w => w.TaskKey.Split('_')[0] == "Report").Count() > MAX_NUMBER_OF_TASK_REPORT) {
                TypeKeyIsTaskInProgressDict["SMS"].RemoveAt(TypeKeyIsTaskInProgressDict["SMS"].IndexOf(TypeKeyIsTaskInProgressDict["SMS"].Where(w => w.TaskKey.Split('_')[0] == "SMS").OrderBy(ob => ob.LastUpdateDateTime).FirstOrDefault()));
            }

            //Check Total Count
            if (TypeKeyIsTaskInProgressDict.Sum(s => s.Value.Count()) > MAX_NUMBER_OF_TASK_TOTAL) {
                var _keyLatestTimeList = TypeKeyIsTaskInProgressDict.Select(s => new { Key = s.Key, Time = s.Value.Max(m => m.LastUpdateDateTime) }).ToList();
                string _oldestKey = _keyLatestTimeList.OrderBy(ob => ob.Time).Select(s => s.Key).FirstOrDefault();

                if (!string.IsNullOrEmpty(_oldestKey))
                    TypeKeyIsTaskInProgressDict.Remove(_oldestKey);
            }
        }

        public enum ENUM_PWD_FORMAT_RESULT {
            PWD_OK,
            PWD_TOO_SHORT,
            PWD_TOO_LONG,
            PWD_NOT_ALL_DIGIT
        }

        #endregion Task

        #region IsBusy
        public static string CurrentMainContentTypeKey = "";
        public static string CurrentPopupContentTypeKey = "";

        private static Dictionary<string, bool> __typeKeyIsBusyDict = new Dictionary<string, bool>();
        public static Dictionary<string, bool> TypeKeyIsBusyDict {
            get { return __typeKeyIsBusyDict; }
        }

        public static bool TypeKeyIsBusy {
            get {
                if (__typeKeyIsBusyDict.ContainsKey(CurrentMainContentTypeKey))
                    return __typeKeyIsBusyDict[CurrentMainContentTypeKey];

                return false;
            }
        }

        public static bool TypeKeyIsPopupBusy {
            get {
                if (__typeKeyIsBusyDict.ContainsKey(CurrentPopupContentTypeKey))
                    return __typeKeyIsBusyDict[CurrentPopupContentTypeKey];

                return false;
            }
        }
        #endregion IsBusy
    }
}