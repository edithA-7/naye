import 'package:starshot/data/db/challenge_dao.dart';
import 'package:starshot/data/models/challenge.dart';

class UserChallengesController {
  final ChallengeDao _dao;

  UserChallengesController({ChallengeDao? dao}) : _dao = dao ?? ChallengeDao();

  Future<List<Challenge>> loadChallenges() {
    return _dao.getAllChallenges();
  }
}
