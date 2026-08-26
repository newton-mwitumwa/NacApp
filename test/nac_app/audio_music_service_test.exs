defmodule NacApp.AudioMusicServiceTest do
  use NacApp.DataCase

  alias NacApp.AudioMusicService
  alias NacApp.AudioMusicService.AudioMusic

  describe "audio_musics" do
    test "create_audio_music/1 allows missing pdf and video files" do
      assert {:ok, %AudioMusic{} = audio_music} =
               AudioMusicService.create_audio_music(%{
                 category_type_id: 1,
                 audio_file: "/uploads/audio_music/audio/hymn.mp3",
                 created_by: 1,
                 updated_by: 1,
                 status: "D"
               })

      assert audio_music.audio_file == "/uploads/audio_music/audio/hymn.mp3"
      assert is_nil(audio_music.pdf_file)
      assert is_nil(audio_music.video_file)
    end

    test "create_audio_music/1 still requires an audio file" do
      assert {:error, %Ecto.Changeset{} = changeset} =
               AudioMusicService.create_audio_music(%{
                 category_type_id: 1,
                 created_by: 1,
                 updated_by: 1,
                 status: "D"
               })

      assert %{audio_file: ["can't be blank"]} = errors_on(changeset)
    end
  end
end
