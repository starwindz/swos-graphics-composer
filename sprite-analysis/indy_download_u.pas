unit indy_download_u;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls, ComCtrls, IniFiles,
  Buttons, DateUtils, ShellAPI, MultiMon, FileCtrl, TlHelp32, ExtActns,
  
  IdBaseComponent, IdComponent, IdTCPConnection, IdTCPClient,
  IdHTTP, IdIOHandler, IdIOHandlerSocket, IdSSLOpenSSL, WinInet;

type
  TIndyDownload = class
  public
    mode : integer;
    downloadProgressBar  : TProgressbar;
    downloadProgressBar2 : TProgressbar;
  public
    function downloadFile(url, folder, fn: string; prg, prg2 : TProgressBar) : boolean;

    function downloadFileInet(url, folder, fn: string; prg, prg2 : TProgressBar) : boolean;
    procedure URL_OnDownloadProgress(Sender: TDownloadURL; Progress, ProgressMax: Cardinal; StatusCode: TURLDownloadStatus;
              StatusText: String; var Cancel: Boolean);

    function downloadFileIndy(url, folder, fn: string; prg, prg2 : TProgressBar) : boolean;
    procedure indyOnWorkBegin(Sender: TObject; AWorkMode: TWorkMode; AWorkCountMax: Int64);
    procedure indyOnWork(Sender: TObject; AWorkMode: TWorkMode; AWorkCount: Int64);
  end;

implementation

function TIndyDownload.downloadFile(url, folder, fn: string; prg, prg2 : TProgressBar) : boolean;
begin
  //prg.Style := pbstNormal;
  //prg2.Style := pbstNormal;

  //prg.SmoothReverse := True;
  //prg2.SmoothReverse := True;

	mode := 1;
  if (mode = 0) then
    result := downloadFileInet(url, folder, fn, prg, prg2)
  else
    result := downloadFileIndy(url, folder, fn, prg, prg2);
end;

function TIndyDownload.downloadFileInet(url, folder, fn: string; prg, prg2 : TProgressBar) : boolean;
var
  DownloadURL: TDownloadURL;
  res : boolean;
  _url : string;
begin
  res := True;
  DeleteUrlCacheEntry(PChar(url));
  DeleteFile(folder + fn);
  DownloadURL := TDownloadURL.Create(nil);
  try
    _url := url + fn;
    _url := StringReplace(_url, ' ', '%20', [rfReplaceAll]);
    DownloadURL.URL := _url;
    DownloadURL.FileName := folder + fn;
    DownloadURL.OnDownloadProgress := URL_OnDownloadProgress;
    DownloadURL.Execute;
  finally
    if Assigned(DownloadURL) then begin
      FreeAndNil(DownloadURL);
      Screen.Cursor := crDefault;
    end;
  end;

  if downloadProgressBar <> nil then begin
    downloadProgressBar.Position := downloadProgressBar.Max;
    downloadProgressBar.Refresh;
  end;
  if downloadProgressBar2 <> nil then begin
    downloadProgressBar2.Position := downloadProgressBar2.Max;
    downloadProgressBar2.Refresh;
  end;

  if FileExists(folder + fn) = false then begin
    Screen.Cursor := crDefault;
    res := False;
    exit;
  end;
end;

procedure TIndyDownload.URL_OnDownloadProgress(Sender: TDownloadURL;
  Progress, ProgressMax: Cardinal; StatusCode: TURLDownloadStatus;
  StatusText: String; var Cancel: Boolean);
begin
  if downloadProgressBar <> nil then begin
    downloadProgressBar.Max := ProgressMax;
    downloadProgressBar.Position := Progress;
    downloadProgressBar.Refresh;
  end;
  if downloadProgressBar2 <> nil then begin
    downloadProgressBar2.Max := ProgressMax;
    downloadProgressBar2.Position := Progress;
    downloadProgressBar2.Refresh;
  end;
  Application.ProcessMessages;
end;


function TIndyDownload.downloadFileIndy(url, folder, fn: string; prg, prg2 : TProgressBar) : boolean;
var
  FS : TFileStream;
  IdHTTP1 : TIdHTTP;
  res : boolean;
  _url : string;
begin
  res := True;

  downloadProgressBar  := prg;
  downloadProgressBar2 := prg2;

  //downloadProgressBar.SmoothReverse := True;
  //downloadProgressBar2.SmoothReverse := True;

  IdHTTP1 := TIdHTTP.Create(nil);
  IdHTTP1.OnWorkBegin := indyOnWorkBegin;
  IdHTTP1.OnWork := indyOnWork;

  FS := TFileStream.Create(folder + fn, fmCreate);
  try
    try
      _url := url + fn;
      _url := StringReplace(_url, ' ', '%20',[rfReplaceAll]);
      IdHTTP1.Get(_url, FS);
    except
	    Screen.Cursor := crDefault;
      res := False;
      showmessage('Error downloading: ' + fn);
      exit;
    end;
  finally
    FS.Free;
    IdHTTP1.Free;
  end;
  if downloadProgressBar <> nil then begin
    downloadProgressBar.Position := downloadProgressBar.Max;
    downloadProgressBar.Refresh;
  end;
  if downloadProgressBar2 <> nil then begin
    downloadProgressBar2.Position := downloadProgressBar2.Max;
    downloadProgressBar2.Refresh;
  end;
  result := res;
end;

procedure TIndyDownload.indyOnWorkBegin(Sender: TObject; AWorkMode: TWorkMode;
  AWorkCountMax: Int64);
begin
   if AWorkMode = wmRead then
   begin
      if downloadProgressBar <> nil then begin
        downloadProgressBar.Max := AWorkCountMax;
        downloadProgressBar.Position := 0;
      end;

      if downloadProgressBar2 <> nil then begin
        downloadProgressBar2.Max := AWorkCountMax;
        downloadProgressBar2.Position := 0;
      end;
   end;
end;

procedure TIndyDownload.indyOnWork(Sender: TObject; AWorkMode: TWorkMode;
  AWorkCount: Int64);
begin
   if AWorkMode=wmRead then begin
     if downloadProgressBar <> nil then begin
       downloadProgressBar.Position := AWorkCount;

       if AWorkCount < downloadProgressBar.Max then begin
         downloadProgressBar.Position := AWorkCount + 1;
         downloadProgressBar.Position := downloadProgressBar.Position - 1;
       end
       else begin
         downloadProgressBar.Max := downloadProgressBar.Max + 1;
         downloadProgressBar.Position := downloadProgressBar.Max;
         downloadProgressBar.Position := downloadProgressBar.Position - 1;
         downloadProgressBar.Max := downloadProgressBar.Max - 1;
       end;

       Application.ProcessMessages;
     end;

     if downloadProgressBar2 <> nil then begin
       downloadProgressBar2.Position := AWorkCount;

       if AWorkCount < downloadProgressBar2.Max then begin
         downloadProgressBar2.Position := AWorkCount + 1;
         downloadProgressBar2.Position := downloadProgressBar2.Position - 1;
       end
       else begin
         downloadProgressBar2.Max := downloadProgressBar2.Max + 1;
         downloadProgressBar2.Position := downloadProgressBar2.Max;
         downloadProgressBar2.Position := downloadProgressBar2.Position - 1;
         downloadProgressBar2.Max := downloadProgressBar2.Max - 1;
       end;

       Application.ProcessMessages;
     end;
   end;
end;

end.
