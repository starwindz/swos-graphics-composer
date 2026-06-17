  // Making .hdf File (Root)
  file_list := TFileListBox.Create(frmMain);
  file_list.Visible := False;   file_list.Parent := frmMain;
  file_list.Mask := gTmpDir + 'temp\files\hdf\*.*';
  file_list.Update;
  fn := gCurDir + 'tools\adftool.in';
  assignfile(fp, fn);   rewrite(fp);
  hdf_file := gCurDir + 'temp\disk_making\_swos_making.hdf';
  hdf_dir := '.';
  pc_dir := gTmpDir + 'temp\files\hdf\';
  n := file_list.Count;
  writeln(fp, hdf_file);   writeln(fp, hdf_dir);
  writeln(fp, pc_dir);     writeln(fp, trim(inttostr(n)));
  for i := 0 to n - 1 do begin
    writeln(fp, file_list.Items[i]);
  end;
  closefile(fp);
  file_list.Free;
  SetCurrentDir(gCurDir + 'tools\');
  exe := '"' + gCurDir + 'tools\adftool.exe' + '"';   param := '';

  frmMain.Refresh;
  frmWait.Label1.Update;
  RunExeAndWait(exe, param, 0);
  SetCurrentDir(gCurDir);
  

  // Making .hdf File (data)
  file_list := TFileListBox.Create(frmMain);
  file_list.Visible := False;   file_list.Parent := frmMain;
  //file_list.Mask := gCurDir + 'temp\files\hdf\data\*.*';
  file_list.Mask := gTmpDir + 'temp\files\hdf\data\*.*';
  file_list.Update;
  fn := gCurDir + 'tools\adftool.in';
  assignfile(fp, fn);   rewrite(fp);
  hdf_file := gCurDir + 'temp\disk_making\_swos_making.hdf';
  hdf_dir := 'data';
  pc_dir := gTmpDir + 'temp\files\hdf\data\';
  n := file_list.Count;
  writeln(fp, hdf_file);   writeln(fp, hdf_dir);
  writeln(fp, pc_dir);     writeln(fp, trim(inttostr(n)));
  for i := 0 to n - 1 do begin
    writeln(fp, file_list.Items[i]);
  end;
  closefile(fp);
  file_list.Free;
  exe := '"' + gCurDir + 'tools\adftool.exe' + '"';   param := '';
  SetCurrentDir(gCurDir + 'tools\');

  frmMain.Refresh;
  frmWait.Label1.Update;
  RunExeAndWait(exe, param, 0);
  SetCurrentDir(gCurDir);

  // Making .hdf File (grafs)
  file_list := TFileListBox.Create(frmMain);
  file_list.Visible := False;   file_list.Parent := frmMain;
  //file_list.Mask := gCurDir + 'temp\files\hdf\grafs\*.*';
  file_list.Mask := gTmpDir + 'temp\files\hdf\grafs\*.*';
  file_list.Update;
  fn := gCurDir + 'tools\adftool.in';
  assignfile(fp, fn);   rewrite(fp);
  hdf_file := gCurDir + 'temp\disk_making\_swos_making.hdf';
  hdf_dir := 'grafs';
  //pc_dir := gCurDir + 'temp\files\hdf\grafs\';
  pc_dir := gTmpDir + 'temp\files\hdf\grafs\';
  n := file_list.Count;
  writeln(fp, hdf_file);   writeln(fp, hdf_dir);
  writeln(fp, pc_dir);     writeln(fp, trim(inttostr(n)));
  for i := 0 to n - 1 do begin
    writeln(fp, file_list.Items[i]);
  end;
  closefile(fp);
  file_list.Free;
  exe := '"' + gCurDir + 'tools\adftool.exe' + '"';   param := '';
  SetCurrentDir(gCurDir + 'tools\');

  frmMain.Refresh;
  frmWait.Label1.Update;
  RunExeAndWait(exe, param, 0);
  SetCurrentDir(gCurDir);

  // Making .hdf File (s)
  file_list := TFileListBox.Create(frmMain);
  file_list.Visible := False;   file_list.Parent := frmMain;
  //file_list.Mask := gCurDir + 'temp\files\hdf\s\*.*';
  file_list.Mask := gTmpDir + 'temp\files\hdf\s\*.*';
  file_list.Update;
  fn := gCurDir + 'tools\adftool.in';
  assignfile(fp, fn);   rewrite(fp);
  hdf_file := gCurDir + 'temp\disk_making\_swos_making.hdf';
  hdf_dir := 's';
  //pc_dir := gCurDir + 'temp\files\hdf\s\';
  pc_dir := gTmpDir + 'temp\files\hdf\s\';
  n := file_list.Count;
  writeln(fp, hdf_file);   writeln(fp, hdf_dir);
  writeln(fp, pc_dir);     writeln(fp, trim(inttostr(n)));
  for i := 0 to n - 1 do begin
    writeln(fp, file_list.Items[i]);
  end;
  closefile(fp);
  file_list.Free;
  exe := '"' + gCurDir + 'tools\adftool.exe' + '"';   param := '';
  SetCurrentDir(gCurDir + 'tools\');

  frmMain.Refresh;
  frmWait.Label1.Update;
  RunExeAndWait(exe, param, 0);
  SetCurrentDir(gCurDir);

  // Making .hdf File (sound)
  file_list := TFileListBox.Create(frmMain);
  file_list.Visible := False;   file_list.Parent := frmMain;
  //file_list.Mask := gCurDir + 'temp\files\hdf\sound\*.*';
  file_list.Mask := gTmpDir + 'temp\files\hdf\sound\*.*';
  file_list.Update;
  fn := gCurDir + 'tools\adftool.in';
  assignfile(fp, fn);   rewrite(fp);
  hdf_file := gCurDir + 'temp\disk_making\_swos_making.hdf';
  hdf_dir := 'sound';
  //pc_dir := gCurDir + 'temp\files\hdf\sound\';
  pc_dir := gTmpDir + 'temp\files\hdf\sound\';
  n := file_list.Count;
  writeln(fp, hdf_file);   writeln(fp, hdf_dir);
  writeln(fp, pc_dir);     writeln(fp, trim(inttostr(n)));
  for i := 0 to n - 1 do begin
    writeln(fp, file_list.Items[i]);
  end;
  closefile(fp);
  file_list.Free;
  exe := '"' + gCurDir + 'tools\adftool.exe' + '"';   param := '';
  SetCurrentDir(gCurDir + 'tools\');

  frmMain.Refresh;
  RunExeAndWait(exe, param, 0);
  SetCurrentDir(gCurDir);

  // Copy completed .hdf
  src := gCurDir + 'temp\disk_making\_swos_making.hdf';
  tar := gCurDir + 'winuae\disks\swos.hdf';
  CopyFile(pchar(src), pchar(tar), false);