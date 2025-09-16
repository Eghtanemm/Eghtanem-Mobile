abstract class ProfileRepo {
  void changePass({required String newPass});

  void changeName({required String namePass});

  void changeEmail({required String newEmail});

  void removeFollow({required String followerEmail});
}
