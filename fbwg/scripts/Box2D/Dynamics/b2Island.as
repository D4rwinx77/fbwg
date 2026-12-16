package Box2D.Dynamics
{
   import Box2D.Collision.b2Manifold;
   import Box2D.Collision.b2ManifoldPoint;
   import Box2D.Common.Math.b2Mat22;
   import Box2D.Common.Math.b2Math;
   import Box2D.Common.Math.b2Vec2;
   import Box2D.Common.b2Settings;
   import Box2D.Dynamics.Contacts.b2Contact;
   import Box2D.Dynamics.Contacts.b2ContactConstraint;
   import Box2D.Dynamics.Contacts.b2ContactConstraintPoint;
   import Box2D.Dynamics.Contacts.b2ContactResult;
   import Box2D.Dynamics.Contacts.b2ContactSolver;
   import Box2D.Dynamics.Joints.b2Joint;
   
   public class b2Island
   {
      
      private static var s_reportCR:b2ContactResult = new b2ContactResult();
      
      public var m_allocator:*;
      
      public var m_listener:b2ContactListener;
      
      public var m_bodies:Array;
      
      public var m_contacts:Array;
      
      public var m_joints:Array;
      
      public var m_bodyCount:int;
      
      public var m_jointCount:int;
      
      public var m_contactCount:int;
      
      public var m_bodyCapacity:int;
      
      public var m_contactCapacity:int;
      
      public var m_jointCapacity:int;
      
      public var m_positionIterationCount:int;
      
      public function b2Island(param1:int, param2:int, param3:int, param4:*, param5:b2ContactListener)
      {
         var _loc6_:int = 0;
         super();
         this.m_bodyCapacity = param1;
         this.m_contactCapacity = param2;
         this.m_jointCapacity = param3;
         this.m_bodyCount = 0;
         this.m_contactCount = 0;
         this.m_jointCount = 0;
         this.m_allocator = param4;
         this.m_listener = param5;
         this.m_bodies = new Array(param1);
         _loc6_ = 0;
         while(_loc6_ < param1)
         {
            this.m_bodies[_loc6_] = null;
            _loc6_++;
         }
         this.m_contacts = new Array(param2);
         _loc6_ = 0;
         while(_loc6_ < param2)
         {
            this.m_contacts[_loc6_] = null;
            _loc6_++;
         }
         this.m_joints = new Array(param3);
         _loc6_ = 0;
         while(_loc6_ < param3)
         {
            this.m_joints[_loc6_] = null;
            _loc6_++;
         }
         this.m_positionIterationCount = 0;
      }
      
      public function Clear() : void
      {
         this.m_bodyCount = 0;
         this.m_contactCount = 0;
         this.m_jointCount = 0;
      }
      
      public function Solve(param1:b2TimeStep, param2:b2Vec2, param3:Boolean, param4:Boolean) : void
      {
         var _loc6_:b2Body = null;
         var _loc5_:int = 0;
         _loc6_ = null;
         var _loc7_:b2Joint = null;
         var _loc8_:int = 0;
         var _loc9_:Boolean = false;
         var _loc10_:Boolean = false;
         var _loc11_:Boolean = false;
         var _loc12_:Number = NaN;
         var _loc13_:Number = NaN;
         var _loc14_:Number = NaN;
         _loc5_ = 0;
         while(_loc5_ < this.m_bodyCount)
         {
            _loc6_ = this.m_bodies[_loc5_];
            if(!_loc6_.IsStatic())
            {
               _loc6_.m_linearVelocity.x += param1.dt * (param2.x + _loc6_.m_invMass * _loc6_.m_force.x);
               _loc6_.m_linearVelocity.y += param1.dt * (param2.y + _loc6_.m_invMass * _loc6_.m_force.y);
               _loc6_.m_angularVelocity += param1.dt * _loc6_.m_invI * _loc6_.m_torque;
               _loc6_.m_force.SetZero();
               _loc6_.m_torque = 0;
               _loc6_.m_linearVelocity.Multiply(b2Math.b2Clamp(1 - param1.dt * _loc6_.m_linearDamping,0,1));
               _loc6_.m_angularVelocity *= b2Math.b2Clamp(1 - param1.dt * _loc6_.m_angularDamping,0,1);
               if(_loc6_.m_linearVelocity.LengthSquared() > b2Settings.b2_maxLinearVelocitySquared)
               {
                  _loc6_.m_linearVelocity.Normalize();
                  _loc6_.m_linearVelocity.x *= b2Settings.b2_maxLinearVelocity;
                  _loc6_.m_linearVelocity.y *= b2Settings.b2_maxLinearVelocity;
               }
               if(_loc6_.m_angularVelocity * _loc6_.m_angularVelocity > b2Settings.b2_maxAngularVelocitySquared)
               {
                  if(_loc6_.m_angularVelocity < 0)
                  {
                     _loc6_.m_angularVelocity = -b2Settings.b2_maxAngularVelocity;
                  }
                  else
                  {
                     _loc6_.m_angularVelocity = b2Settings.b2_maxAngularVelocity;
                  }
               }
            }
            _loc5_++;
         }
         var _loc15_:b2ContactSolver = new b2ContactSolver(param1,this.m_contacts,this.m_contactCount,this.m_allocator);
         _loc15_.InitVelocityConstraints(param1);
         _loc5_ = 0;
         while(_loc5_ < this.m_jointCount)
         {
            _loc7_ = this.m_joints[_loc5_];
            _loc7_.InitVelocityConstraints(param1);
            _loc5_++;
         }
         _loc5_ = 0;
         while(_loc5_ < param1.maxIterations)
         {
            _loc15_.SolveVelocityConstraints();
            _loc8_ = 0;
            while(_loc8_ < this.m_jointCount)
            {
               _loc7_ = this.m_joints[_loc8_];
               _loc7_.SolveVelocityConstraints(param1);
               _loc8_++;
            }
            _loc5_++;
         }
         _loc15_.FinalizeVelocityConstraints();
         _loc5_ = 0;
         while(_loc5_ < this.m_bodyCount)
         {
            _loc6_ = this.m_bodies[_loc5_];
            if(!_loc6_.IsStatic())
            {
               _loc6_.m_sweep.c0.SetV(_loc6_.m_sweep.c);
               _loc6_.m_sweep.a0 = _loc6_.m_sweep.a;
               _loc6_.m_sweep.c.x += param1.dt * _loc6_.m_linearVelocity.x;
               _loc6_.m_sweep.c.y += param1.dt * _loc6_.m_linearVelocity.y;
               _loc6_.m_sweep.a += param1.dt * _loc6_.m_angularVelocity;
               _loc6_.SynchronizeTransform();
            }
            _loc5_++;
         }
         if(param3)
         {
            _loc5_ = 0;
            while(_loc5_ < this.m_jointCount)
            {
               _loc7_ = this.m_joints[_loc5_];
               _loc7_.InitPositionConstraints();
               _loc5_++;
            }
            this.m_positionIterationCount = 0;
            while(this.m_positionIterationCount < param1.maxIterations)
            {
               _loc9_ = _loc15_.SolvePositionConstraints(b2Settings.b2_contactBaumgarte);
               _loc10_ = true;
               _loc5_ = 0;
               while(_loc5_ < this.m_jointCount)
               {
                  _loc7_ = this.m_joints[_loc5_];
                  _loc11_ = _loc7_.SolvePositionConstraints();
                  _loc10_ &&= _loc11_;
                  _loc5_++;
               }
               if(_loc9_ && _loc10_)
               {
                  break;
               }
               ++this.m_positionIterationCount;
            }
         }
         this.Report(_loc15_.m_constraints);
         if(param4)
         {
            _loc12_ = Number.MAX_VALUE;
            _loc13_ = b2Settings.b2_linearSleepTolerance * b2Settings.b2_linearSleepTolerance;
            _loc14_ = b2Settings.b2_angularSleepTolerance * b2Settings.b2_angularSleepTolerance;
            _loc5_ = 0;
            while(_loc5_ < this.m_bodyCount)
            {
               _loc6_ = this.m_bodies[_loc5_];
               if(_loc6_.m_invMass != 0)
               {
                  if((_loc6_.m_flags & b2Body.e_allowSleepFlag) == 0)
                  {
                     _loc6_.m_sleepTime = 0;
                     _loc12_ = 0;
                  }
                  if((_loc6_.m_flags & b2Body.e_allowSleepFlag) == 0 || _loc6_.m_angularVelocity * _loc6_.m_angularVelocity > _loc14_ || b2Math.b2Dot(_loc6_.m_linearVelocity,_loc6_.m_linearVelocity) > _loc13_)
                  {
                     _loc6_.m_sleepTime = 0;
                     _loc12_ = 0;
                  }
                  else
                  {
                     _loc6_.m_sleepTime += param1.dt;
                     _loc12_ = b2Math.b2Min(_loc12_,_loc6_.m_sleepTime);
                  }
               }
               _loc5_++;
            }
            if(_loc12_ >= b2Settings.b2_timeToSleep)
            {
               _loc5_ = 0;
               while(_loc5_ < this.m_bodyCount)
               {
                  _loc6_ = this.m_bodies[_loc5_];
                  _loc6_.m_flags |= b2Body.e_sleepFlag;
                  _loc6_.m_linearVelocity.SetZero();
                  _loc6_.m_angularVelocity = 0;
                  _loc5_++;
               }
            }
         }
      }
      
      public function SolveTOI(param1:b2TimeStep) : void
      {
         var _loc2_:int = 0;
         var _loc3_:b2Body = null;
         var _loc4_:Boolean = false;
         var _loc5_:b2ContactSolver = new b2ContactSolver(param1,this.m_contacts,this.m_contactCount,this.m_allocator);
         _loc2_ = 0;
         while(_loc2_ < param1.maxIterations)
         {
            _loc5_.SolveVelocityConstraints();
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < this.m_bodyCount)
         {
            _loc3_ = this.m_bodies[_loc2_];
            if(!_loc3_.IsStatic())
            {
               _loc3_.m_sweep.c0.SetV(_loc3_.m_sweep.c);
               _loc3_.m_sweep.a0 = _loc3_.m_sweep.a;
               _loc3_.m_sweep.c.x += param1.dt * _loc3_.m_linearVelocity.x;
               _loc3_.m_sweep.c.y += param1.dt * _loc3_.m_linearVelocity.y;
               _loc3_.m_sweep.a += param1.dt * _loc3_.m_angularVelocity;
               _loc3_.SynchronizeTransform();
            }
            _loc2_++;
         }
         var _loc6_:Number = 0.75;
         _loc2_ = 0;
         while(_loc2_ < param1.maxIterations)
         {
            _loc4_ = _loc5_.SolvePositionConstraints(_loc6_);
            if(_loc4_)
            {
               break;
            }
            _loc2_++;
         }
         this.Report(_loc5_.m_constraints);
      }
      
      public function Report(param1:Array) : void
      {
         var _loc2_:b2Mat22 = null;
         var _loc3_:b2Vec2 = null;
         var _loc4_:b2Contact = null;
         var _loc5_:b2ContactConstraint = null;
         var _loc6_:b2ContactResult = null;
         var _loc7_:b2Body = null;
         var _loc8_:int = 0;
         var _loc9_:Array = null;
         var _loc10_:int = 0;
         var _loc11_:b2Manifold = null;
         var _loc12_:int = 0;
         var _loc13_:b2ManifoldPoint = null;
         var _loc14_:b2ContactConstraintPoint = null;
         if(this.m_listener == null)
         {
            return;
         }
         var _loc15_:int = 0;
         while(_loc15_ < this.m_contactCount)
         {
            _loc4_ = this.m_contacts[_loc15_];
            _loc5_ = param1[_loc15_];
            _loc6_ = s_reportCR;
            _loc6_.shape1 = _loc4_.m_shape1;
            _loc6_.shape2 = _loc4_.m_shape2;
            _loc7_ = _loc6_.shape1.m_body;
            _loc8_ = _loc4_.m_manifoldCount;
            _loc9_ = _loc4_.GetManifolds();
            _loc10_ = 0;
            while(_loc10_ < _loc8_)
            {
               _loc11_ = _loc9_[_loc10_];
               _loc6_.normal.SetV(_loc11_.normal);
               _loc12_ = 0;
               while(_loc12_ < _loc11_.pointCount)
               {
                  _loc13_ = _loc11_.points[_loc12_];
                  _loc14_ = _loc5_.points[_loc12_];
                  _loc6_.position = _loc7_.GetWorldPoint(_loc13_.localPoint1);
                  _loc6_.normalImpulse = _loc14_.normalImpulse;
                  _loc6_.tangentImpulse = _loc14_.tangentImpulse;
                  _loc6_.id.key = _loc13_.id.key;
                  this.m_listener.Result(_loc6_);
                  _loc12_++;
               }
               _loc10_++;
            }
            _loc15_++;
         }
      }
      
      public function AddBody(param1:b2Body) : void
      {
         var _loc2_:* = this.m_bodyCount++;
         this.m_bodies[_loc2_] = param1;
      }
      
      public function AddContact(param1:b2Contact) : void
      {
         var _loc2_:* = this.m_contactCount++;
         this.m_contacts[_loc2_] = param1;
      }
      
      public function AddJoint(param1:b2Joint) : void
      {
         var _loc2_:* = this.m_jointCount++;
         this.m_joints[_loc2_] = param1;
      }
   }
}

