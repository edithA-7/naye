import 'package:starshot/data/db/challenge_dao.dart';
import 'package:starshot/data/models/challenge.dart';

class AdminChallengesController {
  final ChallengeDao _dao;

  AdminChallengesController({ChallengeDao? dao}) : _dao = dao ?? ChallengeDao();

  Future<List<Challenge>> loadChallenges() {
    return _dao.getAllChallenges();
  }

  Future<int> saveChallenge(Challenge challenge) {
    if (challenge.id == null) return _dao.insertChallenge(challenge);
    return _dao.updateChallenge(challenge);
  }

  Future<int> deleteChallenge(int id) {
    return _dao.deleteChallenge(id);
  }
}
