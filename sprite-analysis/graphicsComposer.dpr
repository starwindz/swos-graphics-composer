program graphicsComposer;



uses
  Forms,
  analysis_u in 'analysis_u.pas' {frmMain},
  save_as_pf_u in 'save_as_pf_u.pas' {frmSaveAsProjectFile},
  set_adboard_revolving_u in 'set_adboard_revolving_u.pas' {frmSetAdboards},
  adboard_selector_u in 'adboard_selector_u.pas' {frmAdboardSelector},
  new_pf_u in 'new_pf_u.pas' {frmNewProjectFile},
  rename_pf_u in 'rename_pf_u.pas' {frmRenameProjectFile},
  new_ss_a_u in 'new_ss_a_u.pas' {frmNewSpriteSheetAmiga},
  rename_ss_a_u in 'rename_ss_a_u.pas' {frmRenameSpriteSheetAmiga},
  save_as_ss_a_u in 'save_as_ss_a_u.pas' {frmSaveAsSpriteSheetAmiga},
  crowd_setup_u in 'crowd_setup_u.pas' {frmCrowdCreator},
  new_pl_u in 'new_pl_u.pas' {frmNewPitchLayer},
  rename_pl_u in 'rename_pl_u.pas' {frmRenamePitchLayer},
  save_as_pl_u in 'save_as_pl_u.pas' {frmSaveAsPitchLayer},
  project_file_man_u in 'project_file_man_u.pas' {frmProjectFileManagement},
  new_ss_u in 'new_ss_u.pas' {frmNewSpriteSheet},
  rename_ss_u in 'rename_ss_u.pas' {frmRenameSpriteSheet},
  save_as_ss_u in 'save_as_ss_u.pas' {frmSaveAsSpriteSheet},
  wait_u in 'wait_u.pas' {frmWait},
  random_pitch_generator_u in 'random_pitch_generator_u.pas' {frmRandomPitchGenerator},
  browse_pitches_u in 'browse_pitches_u.pas' {frmBrowsePitches},
  preview_random_pitches_u in 'preview_random_pitches_u.pas' {frmPreviewRandomPitches},
  credits_u in 'credits_u.pas' {frmCredits},
  adboards_layout_u in 'adboards_layout_u.pas' {frmAdboardsLayout},
  import_project_u in 'import_project_u.pas' {frmImportProject},
  adboard_setup_u in 'adboard_setup_u.pas' {frmAdboardSetup},
  set_shadow_color_u in 'set_shadow_color_u.pas' {frmSetShadowColor},
  select_your_project_u in 'select_your_project_u.pas' {frmSelectYourProject},
  sprite_encoder_u in 'sprite_encoder_u.pas',
  verify_u in 'verify_u.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.Title := 'SWOS Graphics Composer';
  Application.CreateForm(TfrmMain, frmMain);
  Application.CreateForm(TfrmSaveAsProjectFile, frmSaveAsProjectFile);
  Application.CreateForm(TfrmSetAdboards, frmSetAdboards);
  Application.CreateForm(TfrmAdboardSelector, frmAdboardSelector);
  Application.CreateForm(TfrmNewProjectFile, frmNewProjectFile);
  Application.CreateForm(TfrmRenameProjectFile, frmRenameProjectFile);
  Application.CreateForm(TfrmNewSpriteSheetAmiga, frmNewSpriteSheetAmiga);
  Application.CreateForm(TfrmRenameSpriteSheetAmiga, frmRenameSpriteSheetAmiga);
  Application.CreateForm(TfrmSaveAsSpriteSheetAmiga, frmSaveAsSpriteSheetAmiga);
  Application.CreateForm(TfrmCrowdCreator, frmCrowdCreator);
  Application.CreateForm(TfrmNewPitchLayer, frmNewPitchLayer);
  Application.CreateForm(TfrmRenamePitchLayer, frmRenamePitchLayer);
  Application.CreateForm(TfrmSaveAsPitchLayer, frmSaveAsPitchLayer);
  Application.CreateForm(TfrmProjectFileManagement, frmProjectFileManagement);
  Application.CreateForm(TfrmNewSpriteSheet, frmNewSpriteSheet);
  Application.CreateForm(TfrmRenameSpriteSheet, frmRenameSpriteSheet);
  Application.CreateForm(TfrmSaveAsSpriteSheet, frmSaveAsSpriteSheet);
  Application.CreateForm(TfrmWait, frmWait);
  Application.CreateForm(TfrmRandomPitchGenerator, frmRandomPitchGenerator);
  Application.CreateForm(TfrmBrowsePitches, frmBrowsePitches);
  Application.CreateForm(TfrmPreviewRandomPitches, frmPreviewRandomPitches);
  Application.CreateForm(TfrmCredits, frmCredits);
  Application.CreateForm(TfrmAdboardsLayout, frmAdboardsLayout);
  Application.CreateForm(TfrmImportProject, frmImportProject);
  Application.CreateForm(TfrmAdboardSetup, frmAdboardSetup);
  Application.CreateForm(TfrmSetShadowColor, frmSetShadowColor);
  Application.CreateForm(TfrmSelectYourProject, frmSelectYourProject);
  if VerificationRequested then InstallVerification;  // see verify_u.pas
  Application.Run;
end.
